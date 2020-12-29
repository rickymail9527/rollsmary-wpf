using System;

namespace RollsMary.Share.Models.SMS {

    public class SetSMSCentreModel {
        public long RowID { get; set; }

        /// <summary>
        /// 使用 Global.Constants SMSTemplateType
        /// <para>SMSTemplateType.</para>
        /// </summary>
        public string SMSType { get; set; }

        public int MainCompNo { get; set; }

        public char ActionType { get; set; }

        public string wAgentCodeIn { get; set; }

        public DateTime pDate { get; set; }

        public long? pUpdBy { get; set; }

        public string pGuid { get; set; }

        public bool pPreviewMode { get; set; }

        public bool pNotSendSMS { get; set; }

        public string pIsVoid { get; set; }

        public long wTelebetWalletRowID { get; set; }

        public string pFlowCd { get; set; }
    }
}