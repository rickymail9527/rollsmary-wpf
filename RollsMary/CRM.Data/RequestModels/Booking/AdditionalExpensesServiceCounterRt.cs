using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class AdditionalExpensesServiceCounterRt : BaseRt {

        [DataMember]
        public string wAgentCode1 { get; set; }

        [DataMember]
        public string wAgentCode2 { get; set; }

        [DataMember]
        public string wAgentCName1 { get; set; }

        [DataMember]
        public string wAgentCName2 { get; set; }

        [DataMember]
        public string wDebitStrCounter { get; set; }

        [DataMember]
        public string wReqStrCounter { get; set; }

        [DataMember]
        public string wAccountRequested { get; set; }

        [DataMember]
        public string wDebitAccount { get; set; }

        [DataMember]
        public string wDebitAccountName { get; set; }

        [DataMember]
        public string wAssistantBooker { get; set; }

        [DataMember]
        public string wAssistantBookerName { get; set; }

        [DataMember]
        public string wAssistantBookerPhn { get; set; }

        [DataMember]
        public string wClientRequested { get; set; }

        [DataMember]
        public string wClientRequestedName { get; set; }

        [DataMember]
        public string wDebitClientAccount { get; set; }

        [DataMember]
        public string wDebitClientAccountName { get; set; }

        [DataMember]
        public string wStaffRequested { get; set; }

        [DataMember]
        public string wStaffRequestedName { get; set; }

        [DataMember]
        public string wDepartmentRequested { get; set; }
         
        [DataMember]
        public long wEventCodeRid { get; set; }
    }
}
