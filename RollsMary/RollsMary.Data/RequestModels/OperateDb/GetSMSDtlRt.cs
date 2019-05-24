using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {

    [DataContract]
    public class GetSMSDtlRt : BaseListRt {

        [DataMember]
        public long? pRefRowID { get; set; }
    }
}