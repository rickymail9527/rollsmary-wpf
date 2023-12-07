using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOperateTranStaffRt : BaseListRt {
        [DataMember]
        public long pOperateTranDtlRID { get; set; }

        [DataMember]
        public long? pOpLocationGrpRID { get; set; }

        [DataMember]
        public bool pIsCheck { get; set; }

        [DataMember]
        public bool pIsHavePlaceStaff { get; set; }

    }
}

