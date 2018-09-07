using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class SetOpFollowShiftRp : BaseListRp {
        [DataMember]
        public long RowID { get; set; }

    }
}