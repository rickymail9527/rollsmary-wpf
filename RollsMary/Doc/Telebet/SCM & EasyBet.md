# 電投 & 好易投
## 籌碼運作
```mermaid
graph TD;
    帳房出公柴 --> 場面;
    場面 --> 電投主管;
    電投主管 --> 檯;
    電投主管 --> 定時檢視報表,檢視籌碼;
    定時檢視報表,檢視籌碼 --> 有問題{有問題};
    有問題 --> 電投主管;
```

## 代理, 用戶流程
```mermaid
graph TD;
    代理 --> Wallet[錢包 - 按佔成,貨幣入點];
    Wallet --> 代理派點;
    代理派點 --> CustWallet[客人錢包 - 可用點數];
    CustWallet --> Easybet[大笪地玩兩槍=好易投];
    CustWallet --> Telebet[VIP房=電投];
    
    Easybet --> EASY_ANY[即使同時在VIP房,亦可以投注];
    EASY_ANY --> 存回錢包;

    Telebet --> SCM[入場本金,扣公柴,不用帳房出碼];
    SCM --> HoldCap[由於在槍手手上,直至離場,不能作此局電投外的投注];
    HoldCap --> 離場;
    離場 --- Q1>為何一定要入場離場呢? 為左出訊息?];
    離場 --> 存回錢包;
```

## 轉碼佣金
```mermaid
graph TD;
    Buy[代理買點] --> Cash[現金 10萬,全現金];
    Cash --> Capital[股本 10萬,半現金半股本];
    Capital --> IOU[IOU 20萬,半IOU,25%現金,25$股本];
    IOU --> 一直累計,直至清空錢包,比例清空;
```