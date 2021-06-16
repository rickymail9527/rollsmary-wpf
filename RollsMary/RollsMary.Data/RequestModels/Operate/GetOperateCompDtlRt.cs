using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Operate {

    [DataContract]
    public class GetOperateCompDtlRt : BaseListRt {

        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public long pCompRID { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}