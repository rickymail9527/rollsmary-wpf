using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOperateTranSectionTempRt : BaseListRt {

        [DataMember]
        public long? pOperateTranDtlRID { get; set; }
    }
}
