using System;
using System.Runtime.Serialization;
using RollsMary.Share.Models.SMS;
using RollsMary.Share.Global.Constants;
using System.Collections.Generic;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class SetTransferSMSRt : BaseSMSRt {

        [DataMember]
        public string pSMSType { get; set; }

        [DataMember]
        public SMSDb pSMSDb { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public List<long> pRowIDList { get; set; }

        [DataMember]
        public int pIOUCompNo { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pRefNoBPlay { get; set; }

        [DataMember]
        public string pUpBody { get; set; }

        [DataMember]
        public string pCageCName { get; set; }

        [DataMember]
        public string pCageEName { get; set; }

        [DataMember]
        public string pExcludeAgent { get; set; }

        [DataMember]
        public DateTime pDate { get; set; }

        [DataMember]
        public string pTelNo { get; set; }

        [DataMember]
        public object pData { get; set; }

        [DataMember]
        public long pRollTranID { get; set; }

        [DataMember]
        public decimal pRolling { get; set; }

        [DataMember]
        public SMSAgentUpdateModel pAgentUpdateModel { get; set; }

        [DataMember]
        public SMSOperateCustStatusModel pOperateCustStatusModel { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public long? pUpdBy { get; set; }

        [DataMember]
        public string pSettleTranNo { get; set; }

        [DataMember]
        public bool pSendUpAgent { get; set; }

        [DataMember]
        public string pGuid { get; set; }

        [DataMember]
        public string pExtNo { get; set; }

        [DataMember]
        public bool pPreviewMode { get; set; }

        [DataMember]
        public bool pNotSendMode { get; set; }

        [DataMember]
        public string wTelbCustomerID { get; set; }

        [DataMember]
        public string wCustName { get; set; }

        [DataMember]
        public decimal wCapitalAmt { get; set; }

        [DataMember]
        public decimal wTableCheckOutAmt { get; set; }

        [DataMember]
        public decimal wWinLossAmt { get; set; }

        [DataMember]
        public string wGunner { get; set; }

        [DataMember]
        public DateTime wBettingTime { get; set; }

        [DataMember]
        public string wShift { get; set; }

        [DataMember]
        public string wIsVoid { get; set; }

        //佔成改變需要發SMS的營運公司列表
        [DataMember]
        public List<long> pRatioChgCompIDLst { get; set; }

        //去掉佔成需要發SMS的營運公司列表
        [DataMember]
        public List<long> pDelCompRIDLst { get; set; }

        //營運管理場分多局后的局好
        [DataMember]
        public int pSectionNo { get; set; }

        //判斷是否為要求修改佔成，因為要求修改佔成發送的SMS比較特殊
        //task:#26335,要求修改佔成的離場，來貨人不需要收
        [DataMember]
        public bool pIsUpdateRatio { get; set; }
    }
}