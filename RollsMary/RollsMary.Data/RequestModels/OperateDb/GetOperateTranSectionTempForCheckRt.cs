using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOperateTranSectionTempForCheckRt : BaseListRt {

        [DataMember]
        public long? pOperateTranDtlRID { get; set; }
        [DataMember]
        public int pLastSectionNo { get; set; }
        [DataMember]
        public string pStatusPlace { get; set; }

    }
}
