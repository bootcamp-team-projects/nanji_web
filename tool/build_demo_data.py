"""관리자 화면의 예시 데이터를 만듭니다.

가상의 사용자·활동 기록을 임시 DB에 넣고, 실제 백엔드의 집계 함수
(nanji_app/Python/fastapi/app/services/admin_analytics.py)를 그대로 실행한 결과를
assets/demo/*.json 으로 저장합니다. 그래서 화면은 서버 응답과 같은 형식을 받습니다.

사용법: python3 tool/build_demo_data.py ../nanji_app/Python/fastapi
"""
import datetime as dt
import json
import random
import sys
from pathlib import Path

sys.path.insert(0, sys.argv[1])
from sqlalchemy import create_engine
from sqlalchemy.orm import Session

from app import models as m
from app.db.base import Base
from app.services import admin_analytics as service

NOW = dt.datetime(2026, 12, 26, 15, 20)


class FixedDateTime(dt.datetime):
    @classmethod
    def now(cls, tz=None):
        return NOW


class FixedDate(dt.date):
    @classmethod
    def today(cls):
        return NOW.date()


service.datetime, service.date = FixedDateTime, FixedDate
random.seed(20261226)
db = Session(create_engine("sqlite://"))
Base.metadata.create_all(db.get_bind())

# (이름, 전체 면수, 현재 주차 대수). None은 실시간 정보가 없는 곳
LOTS = [("난지 한강공원", 620, 302), ("망원 한강공원", 332, 241), ("여의도 한강공원", 1776, None),
        ("뚝섬 한강공원", 674, 455), ("잠실 한강공원", 387, 356), ("강서 한강공원", 99, 21)]
HOUR_WEIGHT = [1, 0, 0, 0, 0, 1, 3, 6, 9, 12, 16, 18, 17, 19, 21, 18, 14, 11, 8, 6, 4, 3, 2, 1]


def level(rate):
    return "free" if rate < 40 else "normal" if rate < 70 else "busy" if rate < 90 else "very_busy"


for i, (name, total, used) in enumerate(LOTS, 1):
    db.add(m.ParkingLot(p_id=i, p_name=name, p_display_name=name, p_region_name=name[:2], p_latitude=37.5, p_longitude=126.9,
                        p_total_spaces=total, p_supports_prediction=i == 1, p_created_at=NOW, p_updated_at=NOW))
    if used is not None:
        rate = used / total * 100
        db.add(m.ParkingStatusLog(ps_recorded_at=NOW, ps_created_at=NOW, ps_occupied_spaces=used, ps_available_spaces=total - used,
                                  ps_occupancy_rate=round(rate, 2), ps_congestion_level=level(rate), ps_parking_lot_id=i))
USERS = 180
for u in range(1, USERS + 1):
    db.add(m.User(u_id=u, u_provider="demo", u_provider_user_id=str(u), u_name=f"예시 사용자 {u:03d}", u_created_at=NOW, u_updated_at=NOW))

for day in range(28):
    date = (NOW - dt.timedelta(days=27 - day)).replace(hour=0, minute=0)
    for s in range(random.randint(26, 34) + (22 if date.weekday() >= 5 else 0)):
        user = min(USERS, int(random.expovariate(1 / 55)) + 1)
        lot = random.choices(range(1, 7), [46, 17, 14, 11, 8, 4])[0]
        t = date + dt.timedelta(hours=random.choices(range(24), HOUR_WEIGHT)[0], minutes=random.randint(0, 59))
        steps = [("login", 1, None), ("congestion_view", .94, "실시간 현황"), ("prediction_view", .66, "시간대별 예측"),
                 ("departure_timing_view", .38, "출발 계획"), ("map_view", .34, "지도"), ("favorite_add", .1, "즐겨찾기"), ("notification_set", .07, "빈자리 알림")]
        for action, chance, target in steps:
            if random.random() > chance or t > NOW:
                continue
            db.add(m.UserActionLog(ual_user_id=user, ual_parking_lot_id=lot if target else None, ual_action_type=action,
                                   ual_action_target=target, ual_session_id=f"{day}-{s}", ual_created_at=t))
            t += dt.timedelta(minutes=random.choice([1, 1, 2, 2, 3, 6]))

for u in range(1, USERS + 1):
    if random.random() < .42:
        db.add(m.UserFavoriteParkingLot(ufp_user_id=u, ufp_parking_lot_id=random.choices(range(1, 7), [46, 17, 14, 11, 8, 4])[0], ufp_created_at=NOW))
    if random.random() < .3:
        db.add(m.UserNotificationSetting(uns_user_id=u, uns_notification_type="congestion", uns_is_enabled=True, uns_created_at=NOW, uns_updated_at=NOW))
for n in range(164):
    db.add(m.NotificationLog(nl_user_id=1 + n % USERS, nl_notification_type="congestion", nl_title="예시", nl_body="예시", nl_device_token_id=1,
                             nl_created_at=NOW, nl_read_at=NOW if random.random() < .61 else None))

CURVE = [8, 6, 5, 5, 6, 10, 16, 22, 30, 41, 52, 61, 68, 74, 78, 76, 70, 61, 50, 38, 28, 20, 14, 10]
for day in range(7):
    for hour in range(6, 21):
        for horizon in (60, 120, 180):
            t = (NOW - dt.timedelta(days=6 - day)).replace(hour=hour, minute=0)
            rate = max(2, min(97, CURVE[hour] + (14 if t.weekday() >= 5 else 0) + random.gauss(0, 5)))
            used = round(620 * rate / 100)
            db.add(m.ParkingPrediction(pp_base_time=t - dt.timedelta(minutes=horizon), pp_predicted_time=t, pp_prediction_horizon_minutes=horizon,
                                       pp_predicted_occupied_spaces=used, pp_predicted_available_spaces=620 - used, pp_predicted_occupancy_rate=round(rate, 2),
                                       pp_predicted_congestion_level=level(rate), pp_confidence_score=round({60: .91, 120: .86, 180: .79}[horizon] + random.gauss(0, .02), 2), pp_parking_lot_id=1))
db.commit()

out = Path(__file__).parent.parent / "assets/demo"
for name in ("dashboard", "user_behavior", "parking_analysis", "prediction_analysis", "activity_log"):
    data = getattr(service, f"build_{name}_overview")(db)
    (out / f"{name.replace('_', '-')}.json").write_text(json.dumps(data, ensure_ascii=False, indent=1) + "\n")
    print(name, len(json.dumps(data)))
