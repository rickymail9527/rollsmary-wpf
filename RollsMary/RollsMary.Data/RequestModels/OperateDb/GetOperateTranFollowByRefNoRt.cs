using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOperateTranFollowByRefNoRt : BaseListRt {

        [DataMember]
        public List<TranFollowByRefNo> pRefNoLst { get; set; }

    }

    public class TranFollowByRefNo {
        public string wRefNo { get; set; }
    }
}