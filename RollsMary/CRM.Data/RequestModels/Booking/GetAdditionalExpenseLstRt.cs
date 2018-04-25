using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetAdditionalExpenseLstRt : BaseListRt {
        [DataMember]
        public string pOrderNo { get; set; }

        [DataMember]
        public DateTime? pFromDebitDt { get; set; }

        [DataMember]
        public DateTime? pToDebitDt { get; set; }

        [DataMember]
        public string pDebitAgentCodeIn { get; set; }

        [DataMember]
        public List<MultipleSelection<long>> pDebitCounterRidXML { get; set; }

        [DataMember]
        public string pReqDeptCd { get; set; }

        [DataMember]
        public string pFollowUpDeptCd { get; set; }

        [DataMember]
        public long? pExpenseType { get; set; }

        [DataMember]
        public long? pExpenseSubType { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pReqAgentCodeIn { get; set; }

        [DataMember]
        public List<MultipleSelection<string>> pBookingStatusXML { get; set; }

        [DataMember]
        public string pSort { get; set; }

        [DataMember]
        public string pFromDt { get; set; }

        [DataMember]
        public string pToDt { get; set; }
    }
}
