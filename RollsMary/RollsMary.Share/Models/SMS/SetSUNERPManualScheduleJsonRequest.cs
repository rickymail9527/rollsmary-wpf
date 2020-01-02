using RollsMary.Share.Global.Constants;

namespace RollsMary.Share.Models.SMS {
    public class SetSUNERPManualScheduleJsonRequest : SetSUNERPSMSQueProcsJsonRequest {
        public string pMessage { get; set; }
        public string pRemark { get; set; }
        public string[] pRecipientAgentList { get; set; }
        public string[] pRecipientTelList { get; set; }
        public SetSUNERPManualScheduleJsonRequest(int pCompNo, long pUpdBy, string pMessage, string pRemark, string[] pRecipientAgentList, string[] pRecipientTelList) {
            pSMSType = SUNERPSMSType.MANUAL_SCHEDULE;
            this.pCompNo = pCompNo;
            this.pUpdBy = pUpdBy;
            this.pMessage = pMessage;
            this.pRemark = pRemark;
            this.pRecipientAgentList = pRecipientAgentList;
            this.pRecipientTelList = pRecipientTelList;
        }
    }
}
