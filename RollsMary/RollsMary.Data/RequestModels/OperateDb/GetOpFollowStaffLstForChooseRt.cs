using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOpFollowStaffLstForChooseRt : BaseListRt {

        [DataMember]
        public string pDutySiteCode { get; set; }

        [DataMember]
        public DateTime pDate { get; set; }

        [DataMember]
        public string pSearchText { get; set; }
    }
}
