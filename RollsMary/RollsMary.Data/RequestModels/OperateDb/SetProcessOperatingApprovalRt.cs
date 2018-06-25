using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class SetProcessOperatingApprovalRt : BaseListRt {
        [DataMember]
        public long pOperateTranDtlRID { get; set; }

        [DataMember]
        public string pStatusOperate { get; set; }

        [DataMember]
        public string pSetStatusPlace { get; set; }

        [DataMember]
        public decimal pRolling { get; set; }

        [DataMember]
        public decimal pWinLoss { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }
    }
}
