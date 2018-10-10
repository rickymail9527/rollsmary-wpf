using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;

namespace RollsMary.Share.Models.SMS {

    public class SetSMSModel {
        public long RowID { get; set; }

        public List<long> pRowIDList { get; set; }

        /// <summary>
        /// 使用 Global.Constants SMSTemplateType
        /// <para>SMSTemplateType.</para>
        /// </summary>
        public string SMSType { get; set; }
        public SMSDb pSMSDb { get; set; }

        public int MainCompNo { get; set; }

        public char ActionType { get; set; }

        public string wAgentCodeIn { get; set; }

        public string wCurrCode { get; set; }

        public string pTelNo { get; set; }

        public DateTime pDate { get; set; }

        public object pData { get; set; }

        public List<object> pDataLst { get; set; }

        public SMSAgentUpdateModel pAgnetUpdateModel { get; set; }
        public SMSOperateCustStatusModel pOperateCustStatusModel { get; set; }
        public long? pUpdBy { get; set; }

        public string pSettleTranNo { get; set; }

        public bool pSendUpAgent { get; set; }

        public long pRollTranID { get; set; }

        public string pRefNoBPlay { get; set; }

        public int pIOUCompNo { get; set; }

        public string pGuid { get; set; }

        public decimal pRolling { get; set; }

        public string pExtNo { get; set; }

        public bool pPreviewMode { get; set; }

        public bool pNotSendSMS { get; set; }

        public string pIsVoid { get; set; }

        public string pLangCd { get; set; }

        public char pPrevStatus { get; set; }

        public bool pIsAddCapital { get; set; }

        public bool pIsPreStatusAddCap { get; set; }

        //Out Store Limit
        public string pToAgentCodeIn { get; set; }
        public long? pAuthBy { get; set; }
        public decimal pStoreAmt { get; set; }
        public string pResult { get; set; }
        public string pTranType { get; set; }
        public string pRemark { get; set; }
        //public SMSWinLossModel pSMSWinLossModel { get; set; }

        //營運管理局號
        public int pSectionNo { get; set; }

        //判斷是否為要求修改佔成，因為要求修改佔成發送的SMS比較特殊
        //task:#26335,要求修改佔成的離場，來貨人不需要收
        public bool pIsUpdateRatio { get; set; }

        public string pCustWinLossDiffStr { get; set; }

        public SMSFirstRollFollowModel pSMSFirstRollFollowModel { get; set; }

        public List<string> pOrgSMSTel { get; set; }

        public SMSAgentFollowUpdModel pSMSAgentFollowUpdModel { get; set; }

        public SMSSpecialAgentCategoryModel pSMSSpecialAgentCategoryModel { get; set; }

        public string pTripTableName { get; set; }

        public bool pResend { get; set; }

        public SMSIOURejectModel pSMSIOURejectModel { get; set; }

        /*
         * For 3.5 recovery user
         */
        public int pMainCompNo { get; set; }

        public int pCompNo { get; set; }

        public string pLocation { get; set; }

        public string pCageCodeIn { get; set; }

        public string pCageCName { get; set; }

        public string pCageEName { get; set; }

        public string pLineGrp { get; set; }

        public string pShift { get; set; }

        public bool pIsOffline { get; set; }
    }
}