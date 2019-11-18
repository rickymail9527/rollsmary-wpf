using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOperateCompCreditRt : BaseListRt {

        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public long pOperateCompRID { get; set; }

        [DataMember]
        public string pCompName { get; set; }

        [DataMember]
        public string pNoStatus { get; set; }
    }
}
