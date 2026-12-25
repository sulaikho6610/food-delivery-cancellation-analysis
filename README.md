# Food Delivery Order Cancellation Analysis

วิเคราะห์สาเหตุและจุดผิดปกติของการยกเลิกออเดอร์แอปสั่งอาหาร เพื่อช่วยให้ฝ่ายปฏิบัติการ (Operations) มองเห็นเขตและช่วงเวลาที่เกิดปัญหาสูงผิดปกติ รวมถึงจัดลำดับความสำคัญในการแก้ปัญหาระหว่างไรเดอร์ไม่รับงาน (`NO_RIDER`) และร้านปิด (`STORE_CLOSED`)

## โครงสร้างโปรเจกต์

```text
food-delivery-cancellation-analysis/
├── README.md
├── data/
│   └── sample_orders.csv
├── sql/
│   └── cancellation_analysis.sql
└── dashboard/
    └── dashboard_preview.png
