using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models.SMS;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMS {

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
        public string pLocation { get; set; }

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

        [DataMember]
        public char pPrevStatus { get; set; }

        [DataMember]
        public char wActionType { get; set; }

        [DataMember]
        public string pToAgentCodeIn { get; set; }

        [DataMember]
        public long? pAuthBy { get; set; }

        [DataMember]
        public decimal pStoreAmt { get; set; }

        [DataMember]
        public string pResult { get; set; }

        [DataMember]
        public string pTranType { get; set; }

        [DataMember]
        public string pRemark { get; set; }

        [DataMember]
        public string pCustWinLossDiffStr { get; set; }

        [DataMember]
        public SMSFirstRollFollowModel pSMSFirstRollFollowModel { get; set; }

        [DataMember]
        public List<string> pOrgSMSTel { get; set; }

        [DataMember]
        public SMSAgentFollowUpdModel pSMSAgentFollowUpdModel { get; set; }

        [DataMember]
        public bool pIsAddCapital { get; set; }

        [DataMember]
        public bool pIsPreStatusAddCap { get; set; }

        [DataMember]
        public SMSSpecialAgentCategoryModel pSMSSpecialAgentCategoryModel { get; set; }

        [DataMember]
        public DateTime? pActionDt { get; set; }

        [DataMember]
        public string pTripTableName { get; set; }

        [DataMember]
        public SMSIOURejectModel pSMSIOURejectModel { get; set; }

        [DataMember]
        public bool pResend { get; set; }

        [DataMember]
        public string pRemindAgentType { get; set; }

        [DataMember]
        public string pRemindType { get; set; }

        [DataMember]
        public SMSMDMonitorLstModel pSMSMDMonitorLstModel { get; set; }

        [DataMember]
        public SMSBirthdayReminderModel pSMSBirthdayReminderModel { get; set; }

        [DataMember]
        public SMSRecoveryModel pSMSRecoveryModel { get; set; }

        [DataMember]
        public string pFlowCd { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pTableName { get; set; }

        [DataMember]
        public decimal pRollingCentreCashAmt { get; set; }

        [DataMember]
        public SMSExpenseModel pSMSExpenseModel { get; set; }

        [DataMember]
        public int pFromMarkerReturnDay { get; set; }

        [DataMember]
        public int pToMarkerReturnDay { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pIsSendVIPFollow { get; set; }
    }
}
