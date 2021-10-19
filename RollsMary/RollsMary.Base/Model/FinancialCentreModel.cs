using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;

namespace RollsMary.Base.Model {

    public class FinancialCentreModel : ModelBase {
        private FinancialDisplayType _DisplayType = FinancialDisplayType.ALL;
        public FinancialDisplayType pDisplayType { get { return _DisplayType; } set { _DisplayType = value; } }

        // Telebet Flow
        public string wSessionIDStr { get; set; }

        public long wSessionID { get; set; }

        public long wTelebetRowID { get; set; }

        public long wCustomerRID { get; set; }

        public decimal wAmount { get; set; }

        public string wCurrCode { get; set; }

        public long wPropsChipRowID { get; set; }

        public string wTranType { get; set; }

        public long wTelebetTranDtlRowID { get; set; }

        public string wFinancialServiceType { get; set; }

        public string wPropsChipAgentCodeIn { get; set; }

        public string wRemark { get; set; }

        public string wTelbCustomerID { get; set; }

        public string wBPlayRefNo { get; set; }

        public long wBPlayRowID { get; set; }

        public long wTelebetWalletRowID { get; set; }
        public string wTelebetWalletUUID { get; set; }
        public long wIVRActionVerifyRequestDtlRid { get; set; }

        public string wExtendSysRemark { get; set; }

        public string MarkerActionType { get; set; }

        public RequestModel RequestDtl { get; set; }

        public long RequestRID { get; set; }

        public string wCapitalType { get; set; }

        public string wOperateRefNo { get; set; }

        public long wAdmissionID { get; set; }
        public char wRateType { get; set; }
        public string wSettleCurrCode { get; set; }

        public string wMTBBatchGuid { get; set; } //只是好E投錢包會用到
        public decimal wMTBRatio { get; set; } //只是好E投錢包會用到

        /// <summary>
        /// FOR ROLLING CENTRE
        /// </summary>
        public string wRollingBatchGuid { get; set; }
        public string wRollingCentreRefNo { get; set; }
        public string wRollingCentrePlayType { get; set; }
        public string wRollingAgentCodeIn { get; set; }

        public TransferRollingModel RollingDtl { get; set; }

        private bool _wCRMSkipAuth = false;
        public bool wCRMSkipAuth { get { return _wCRMSkipAuth; } set { _wCRMSkipAuth = value; } }

        private bool _wCRMSkipIVR = false;
        public bool wCRMSkipIVR { get { return _wCRMSkipIVR; } set { _wCRMSkipIVR = value; } }

        private bool _wIsShowDollar = false;
        public bool wIsShowDollar { get { return _wIsShowDollar; } set { _wIsShowDollar = value; } }


        public string wCustName { get; set; }

        public string wIDNo { get; set; }
        private char _wIsHiddenPlay = 'N';
        public char wIsHiddenPlay { get { return _wIsHiddenPlay; } set { _wIsHiddenPlay = value; } }

    }
}