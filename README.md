<div align="center">

# SteelGuardian: 정상만 보고 불량을 찾는 금속 부품 표면 검사

**불량 사진 없이 정상 사진만으로 학습하는 비지도 이상탐지(PatchCore)와 3단계 공정 판정(Pass / Rework / Scrap)**

![Python](https://img.shields.io/badge/Python-3776AB?logo=python&logoColor=white)
![PyTorch](https://img.shields.io/badge/PyTorch-EE4C2C?logo=pytorch&logoColor=white)
![PatchCore](https://img.shields.io/badge/PatchCore-CVPR%202022-orange)
![FastAPI](https://img.shields.io/badge/FastAPI-009688?logo=fastapi&logoColor=white)
![Streamlit](https://img.shields.io/badge/Streamlit-FF4B4B?logo=streamlit&logoColor=white)

K-뉴딜 아카데미 2026 AI 해커톤 (비전AI / 딥러닝 과정) · 5인 팀 · 수상

</div>

## 🎬 소개 영상

![SteelGuardian 소개 미리보기](docs/demo_preview.gif)

전체 영상(2분)은 [여기서 받을 수 있어요](https://github.com/chajuhyun/steelguardian-anomaly-inspection/raw/main/docs/steelguardian_video.mp4).

## 왜 비지도 학습인가

제조 현장에는 정상품 사진은 많지만 불량품 사진은 드물어요. YOLO 같은 지도학습은 불량 사진 수천 장과 라벨이 필요하고, **학습하지 않은 새로운 결함은 정상으로 통과시킬 수 있어요.** 그래서 정상 부품의 패턴만 학습하고, 정상 분포에서 벗어난 부분을 결함으로 찾는 PatchCore를 골랐어요.

## 내가 맡은 부분: AI / 비전 모델링 (Role 1)

- **PatchCore 모델링**: ResNet18 특징으로 정상 패치 메모리 뱅크를 만들고 이상 점수 계산
- **임계치 최적화**: 운영 모드 3종에 맞춘 임계치 산정 (안전 우선 0.600 / 처리량 0.645 / 경계 구간 0.58~0.65는 사람이 2차 판정)
- **성능 평가**: AUROC, Recall, F1, 5개 시드 교차검증
- **강건성 평가**: 카메라 악조건 7가지(조도 ±10%, 가우시안 잡음, 회전 ±2°, JPEG 압축)에서 판정이 바뀌는지 시험

## 결과 (MVTec AD `metal_nut`, 115장)

| 지표 | 결과 |
|---|---|
| Image AUROC | **0.9971** |
| 불량 검출 Recall (안전 우선 모드) | **100%** (seed 42 기준). 5개 시드 교차검증 98.92~100% |
| Image F1 | 0.9841 |
| Pixel AUROC / AU-PRO@0.3 | 0.9634 / 0.9047 |
| 정상 부품 폐기 오판 | 0건 / 22건 |
| CPU 추론 시간 | 평균 **103.4 ms**, P95 112.5 ms (GPU 없음) |

**강건성 시험에서 찾은 한계**: 임계치 바로 위에 있던 변색 샘플 하나(`color/004.png`, 점수 0.6013)가 조도 10% 감소, +2° 회전, JPEG 품질 70에서 정상으로 바뀌었어요. 2D 외관 검사가 조명과 정렬에 민감하다는 뜻이라, 현장에서는 차광 챔버와 지그 정렬이 필요하다고 정리했어요.

## 팀 구성과 폴더

| 폴더 | 역할 | 담당 |
|---|---|---|
| [`role_1_ai_vision/`](role_1_ai_vision) | PatchCore 엔진, 임계치, 평가, 강건성 시험 | 김지민, **차주현** |
| [`role_1a_data_benchmark/`](role_1a_data_benchmark) | 데이터 검수, 벤치마크, 신규 부품 온보딩 파일럿 | 김지민, **차주현** |
| [`role_2_backend_security/`](role_2_backend_security) | FastAPI 추론 API, 모델 핫스왑 보안 | 허재원 |
| [`role_3_mes_domain/`](role_3_mes_domain) | 3단계 공정 판정 규칙, MES 감사 로그 | 허재원 |
| [`role_4_frontend_ui/`](role_4_frontend_ui) | Streamlit 실시간 관제 대시보드 | 주현규 |
| | 총괄, 아키텍처, 발표 | 전종현 (팀장) |

## 실행

데이터셋([MVTec AD](https://www.mvtec.com/company/research/datasets/mvtec-ad), CC BY-NC-SA 4.0)과 모델 가중치는 용량과 라이선스 때문에 레포에 넣지 않았어요. 각 역할 폴더의 README에 설치와 실행 방법이 있어요.

```bash
cd role_1_ai_vision
pip install -r requirements.txt
python tests/test_robustness.py      # 카메라 악조건 강건성 시험
```

## 한계

- 공개 벤치마크(MVTec AD) 기준 결과예요. 실제 생산 부품 사진으로는 검증하지 않았어요.
- 패치 기반 방식이라 국소 표면 결함(스크래치, 찍힘, 변색)에 맞춰져 있고, 전체 형상 변형이나 치수 불량은 범위 밖이에요.

## 📄 자료

| 파일 | 내용 |
|---|---|
| [steelguardian_video.mp4](https://github.com/chajuhyun/steelguardian-anomaly-inspection/raw/main/docs/steelguardian_video.mp4) | 해커톤 최종 소개 영상 (2분) |
| [발표자료_SteelGuardian.pdf](docs/발표자료_SteelGuardian.pdf) | 해커톤 발표 자료 |
| [보고서_AI비전_성능_과적합_분석.pdf](docs/보고서_AI비전_성능_과적합_분석.pdf) | AI 비전 파트 성능·과적합 분석 보고서 |
