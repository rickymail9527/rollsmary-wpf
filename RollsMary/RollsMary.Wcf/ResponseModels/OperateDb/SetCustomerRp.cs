using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class SetCustomerRp : BaseListRp {
        [DataMember]
        public long ReturnRowID { get; set; }

    }
}
