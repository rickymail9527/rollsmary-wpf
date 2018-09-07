using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOpFollowShift_ByRowIDRt : BaseListRt {

        [DataMember]
        public long pRowID { get; set; }


    }
}
