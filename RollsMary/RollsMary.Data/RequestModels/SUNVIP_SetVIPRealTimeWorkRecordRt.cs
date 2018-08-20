
using RollsMary.Data.DataContext.VIPContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    public class SUNVIP_SetVIPRealTimeWorkRecordRt : BaseListRt {


        [DataMember]
        public List<VIPRealTimeWorkRecordHdrModel> GetVIPServiceData { get; set; }

        [DataMember]
        public List<GetVIPRealTimeWorkRecordListResult> GetVIPServiceDtlData { get; set; }

        [DataMember]
        public List<GetVIPServiceStaffResult> StaffData { get; set; }

        [DataMember]
        public List<GetVIPServiceAgentListResult> AgentData { get; set; }

        [DataMember]
        public char pActionType { get; set; }


    }



}

