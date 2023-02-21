using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class SetCustomerMergerRt : BaseRt {

        [DataMember]
        public string pSourceID { get; set; }

        [DataMember]
        public string pTargetID { get; set; }

        [DataMember]
        public string pMasterID { get; set; }

        [DataMember]
        public string pCustCName { get; set; }

        [DataMember]
        public string pUpdBy { get; set; }
    }
}