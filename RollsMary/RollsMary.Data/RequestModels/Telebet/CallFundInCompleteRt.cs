using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class CallFundInCompleteRt : BaseRt {
        [DataMember]
        public long pAdmissionId { get; set; }

        [DataMember]
        public string pMmemberLogin { get; set; }

        [DataMember]
        public long pFundInOutId { get; set; }

        [DataMember]
        public long pExternalFundInOutId { get; set; }

        [DataMember]
        public bool pIsApproved { get; set; }

        [DataMember]
        public decimal pAmount { get; set; }

        [DataMember]
        public bool pIsUpdateSysStatus { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }

    }
}
