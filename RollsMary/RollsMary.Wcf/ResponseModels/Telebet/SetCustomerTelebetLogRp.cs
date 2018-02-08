using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class SetCustomerTelebetLogRp : BaseRp {
        [DataMember]
        public bool pResult { get; set; }

        [DataMember]
        public string pRtnCode { get; set; }

        [DataMember]
        public string pErrMessage { get; set; }
    }
}