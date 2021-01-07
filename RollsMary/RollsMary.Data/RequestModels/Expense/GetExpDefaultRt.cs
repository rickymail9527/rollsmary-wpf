using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Expense {

    [DataContract]
    public class GetExpDefaultRt : BaseListRt {

        [DataMember]
        public string pExpTypeCode { get; set; }

        [DataMember]
        public string pExpTargetCode { get; set; }

        [DataMember]
        public string pExpCode { get; set; }

        [DataMember]
        public string pExpSubCode1 { get; set; }
    }
}