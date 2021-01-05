using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {
    public class GetRollingCenterLstRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public DateTime? pStartDate { get; set; }

        [DataMember]
        public DateTime? pEndDate { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public char pShowOutStanding { get; set; }

        [DataMember]
        public int pPageSize { get; set; }

        [DataMember]
        public int pPageNum { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }
        [DataMember]
        public string pRefTranNo { get; set; }
        [DataMember]
        public long pCustomerRID { get; set; }
        [DataMember]
        public string pDepositor { get; set; }
    }
}
