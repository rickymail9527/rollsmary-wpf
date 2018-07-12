using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class CheckGetTelFromCRMRt : BaseSMSRt {

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public long? pReferRid { get; set; }
    }
}