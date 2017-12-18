using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels {

    [DataContract]
    public class GetByKeyRt : BaseListRt {

        [DataMember]
        public long? RowID { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}