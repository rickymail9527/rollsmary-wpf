using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetMOpFollowShift_ByRowIDRt : BaseListRt {

        [DataMember]
        public long pRowID { get; set; }


    }
}
