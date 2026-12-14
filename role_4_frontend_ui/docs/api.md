# POSCO Smart Factory AI Defect Inspection API Contract

## 1. 개요 (Overview)
본 문서는 포스코 제철 가공 공정의 체결용 금속 부품(Metal Nut) 표면 품질 검사를 위한 실시간 비지도 이상탐지 REST API 규격서입니다.

- **기본 접속 URL:** `http://127.0.0.1:8000` (단일 PC 로컬) 또는 `http://<호스트_IP>:8000` (`0.0.0.0` 바인딩 시 동일 LAN/Wi-Fi 외부 접속 지원)
- **버전:** `v1` (`1.2.0-eq7-leakfree`)
- **데이터 포맷:** JSON (응답), multipart/form-data (요청)

---

## 2. 왜 이 API 구조인가? (Design Rationale)
1. **단일 의사결정 진입점 (`rule_engine.py`) 기반 판정-히트맵-라벨 완전 동기화:**
   - 운영 모드별 임계치(`SAFETY_FIRST: 0.600`, `BALANCED_THROUGHPUT: 0.635`, `HUMAN_IN_THE_LOOP: 0.600`)에 따라 `decision == "PASS"`일 경우 `heatmap_display: "SUPPRESSED_BELOW_THRESHOLD"` 및 `pattern_estimate: null`로 동기화하여 판정과 시각화 간 모순을 원천 차단합니다.
2. **클리핑 없는 실제 결함 면적(`defect_area_ratio`) + 다중 특징 근거(`decision_basis`):**
   - `defect_area_ratio`에 어떠한 인위적 상·하한 클리핑도 가하지 않으며, 검증셋(`train/good` 30장, 메모리 뱅크 190장과 교집합 0%) 통계에서 유도된 `peak_patch_distance`, `edge_region_ratio`, `defect_area_ratio` 다중 특징 조합으로 `REWORK`와 `SCRAP`을 분기합니다.
3. **PatchCore 원논문 Eq. 6·7 ($\mathcal{N}_b(m^*)$ 근방 밀도 재가중) 정밀 구현:**
   - 최대 1-NN 거리를 갖는 테스트 패치 $m^{\text{test},*}$의 최근접 메모리 패치 $m^*$를 찾고, 메모리 뱅크 내부에서 $m^*$의 $b=9$개 최근접 이웃 $\mathcal{N}_b(m^*)$과의 거리로 재가중한 점수를 반환합니다.

---

## 3. 엔드포인트 명세

### 3.1 헬스체크 (Health Check)
- **URL:** `GET /health`
- **응답:**
```json
{
  "status": "healthy",
  "model": "PatchCore-ResNet18-Coreset6000-Eq7",
  "engine_version": "1.2.0-eq7-leakfree",
  "model_hash": "a1b2c3d4e5f6",
  "threshold_source": "train/good_30_val_split (Zero Overlap with 190-image Memory Bank, 5-seed zero-overlap stratified verified, test_leakage=False)",
  "version": "1.2.0",
  "device": "cpu"
}
```

### 3.2 공식 검증 감사 리포트 조회 (Evaluation Audit Report)
- **URL:** `GET /v1/defects/evaluation`
- **설명:** `results/evaluation.json`에 저장된 5-Seed 교집합 0% 무누수 검증(`overlap_between_memory_bank_and_calibration: 0`), 원논문 Eq. 6·7 재가중 전후 AUROC 비교, 운영 모드별 동기화 검증 및 `700×700` 원본 좌표계 지표를 반환합니다.

### 3.3 결함 검사 (Inspect Defect)
- **URL:** `POST /v1/defects/inspect`
- **Content-Type:** `multipart/form-data`
- **요청 파라미터:**
  - `file`: 이미지 파일 (PNG, JPG, JPEG, BMP, WEBP 필수)
  - `camera_id` (선택): 검사 카메라 식별자 (기본값: `CAM_FINISHING_01`)
  - `operating_mode` (선택): 운영 임계치 모드 (`SAFETY_FIRST` | `BALANCED_THROUGHPUT` | `HUMAN_IN_THE_LOOP`, 기본값: `SAFETY_FIRST`)
  - `part_geometry` (선택): 부품 기하 모드 (`generic` [기본값: 국소 이상 최적화, 링 마스크 미적용] | `circular_jig` [원형 너트 전용 링 마스크])
  - `include_heatmap` (선택): 결함 히트맵 base64 포함 여부 (기본값: `true`)

- **성공 응답 (200 OK):**
```json
{
  "inspection_id": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
  "timestamp": "2026-11-06T12:00:00Z",
  "camera_id": "CAM_FINISHING_01",
  "part_id": "metal_nut_default",
  "model_part_id": "metal_nut_default",
  "model_sha256": "4d118c709f018d963840742f10b8cf8b5bc08b982162985160b73c434220b30d",
  "model_version": "1.0.0",
  "activated_at": "2026-11-06T12:00:00Z",
  "part_geometry": "generic",
  "structural_shape_check": "NOT_PERFORMED",
  "global_deformation_coverage": "LIMITED",
  "mock": false,
  "decision": "SCRAP",
  "decision_threshold": 0.6,
  "decision_basis": [
    "extreme_peak_patch_distance"
  ],
  "heatmap_display": "ACTIVE_ANOMALY",
  "reason_code": "CRITICAL_SHAPE_DEFORMATION",
  "anomaly_score": 0.7421,
  "normalized_anomaly_score": 0.7421,
  "raw_anomaly_score": 0.5612,
  "raw_distance": 0.5612,
  "raw_max_1nn_score": 0.6318,
  "raw_top1_eq6": 0.6318,
  "peak_patch_distance": 0.6318,
  "defect_area_ratio": 0.0412,
  "edge_region_ratio": null,
  "outer_ring_ratio": null,
  "edge_metric_status": "NOT_APPLICABLE_FOR_GENERIC_PART",
  "structural_defect_likelihood": 0.842,
  "estimated_defect_pattern": "STRUCTURAL_DEFORMATION_ESTIMATE (rule-based: bent/flip/outer-thread)",
  "pattern_estimate": "STRUCTURAL_DEFORMATION_ESTIMATE (rule-based: bent/flip/outer-thread)",
  "manual_review_recommended": false,
  "operating_mode": "SAFETY_FIRST",
  "interlock": true,
  "summary": "치명적 구조/외곽 변형 추정(STRUCTURAL_DEFORMATION_ESTIMATE) 감지! 비상 인터록을 발령하고 즉시 폐기 처리합니다.",
  "engine_version": "1.2.1-eq7-stratified-offline",
  "model_hash": "4d118c709f01",
  "threshold_source": "train/good_30_val_split (seed=42 brightness_stratified, Zero Overlap)",
  "inference_mode": "FASTAPI_REST_SERVER",
  "heatmap_base64": "iVBORw0KGgoAAAANSUhEUgAA..."
}
```

### 3.4 모델 레지스트리 조회 (Model Registry)
- **URL:** `GET /v1/models`
- **설명:** 현재 서버에 활성화된 부품 모델 정보와 `models/` 내 사용 가능한 모델 목록(SHA256, confidence_tier, split_overlap 등)을 반환합니다.

### 3.5 모델 원자적 핫스왑 활성화 (Activate Model)
- **URL:** `POST /v1/models/activate`
- **요청 Body:**
```json
{
  "part_id": "custom_part_bank",
  "expected_sha256": "5c5f6608680e353ac786303db434a58d521959f1d2e3925434335b9149210551"
}
```
- **보안 검증:** SHA256 체크섬 불일치 시 400 반환, 검증셋 교집합(`bank_validation_overlap != 0`) 감지 시 409 반환, 실패 시 기존 모델 100% 유지.
