from fastapi import FastAPI
from pydantic import BaseModel
import pandas as pd
import joblib
from math import radians, sin, cos, sqrt, atan2

# -------------------------------
# LOAD MODEL + DATA
# -------------------------------
model = joblib.load("model_with_category.pkl")
feature_cols = joblib.load("features.pkl")
df = joblib.load("data_encoded.pkl")

app = FastAPI()

# -------------------------------
# DISTANCE FUNCTION
# -------------------------------
def haversine(lat1, lon1, lat2, lon2):
    R = 6371
    dlat = radians(lat2 - lat1)
    dlon = radians(lon2 - lon1)

    a = sin(dlat/2)**2 + cos(radians(lat1)) * cos(radians(lat2)) * sin(dlon/2)**2
    c = 2 * atan2(sqrt(a), sqrt(1-a))
    return R * c

# -------------------------------
# REQUEST MODEL
# -------------------------------
class RequestData(BaseModel):
    latitude: float
    longitude: float
    category: str


# -------------------------------
# MAIN PREDICTION API
# -------------------------------
@app.post("/recommend")
def recommend(data: RequestData):

    category_col = f"Category_{data.category}"

    if category_col not in df.columns:
        return {"error": "Category not found"}

    filtered = df[df[category_col] == 1].copy()

    # safety
    if "ID" not in filtered.columns:
        filtered["ID"] = filtered.index + 1

    if "Name" not in filtered.columns:
        filtered["Name"] = "Item_" + filtered["ID"].astype(str)

    # distance
    filtered["distance"] = filtered.apply(
        lambda r: haversine(data.latitude, data.longitude, r["Latitude"], r["longitude"]),
        axis=1
    )

    # prediction
    X = filtered[feature_cols]
    filtered["score"] = model.predict(X)

    # top 3
    top = filtered.sort_values("score", ascending=False).head(3)

    return {
        "results": [
            {
                "id": int(row["ID"]),
                "name": row["Name"],
                "category": data.category,
                "latitude": row["Latitude"],
                "longitude": row["longitude"],
                "distance_km": round(row["distance"], 2),
                "score": float(row["score"])
            }
            for _, row in top.iterrows()
        ]
    }


# -------------------------------
# DETAILS API (FOR MOBILE APP)
# -------------------------------
@app.get("/details/{item_id}")
def get_details(item_id: int):

    item = df[df["ID"] == item_id]

    if item.empty:
        return {"error": "Not found"}

    row = item.iloc[0]

    return {
        "id": int(row["ID"]),
        "name": row.get("Name", ""),
        "latitude": row["Latitude"],
        "longitude": row["longitude"],
        "category_data": row.to_dict()
    }


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)