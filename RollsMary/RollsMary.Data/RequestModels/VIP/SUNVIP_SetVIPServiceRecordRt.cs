using RollsMary.Data.DataContext.VIPContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    public class SUNVIP_SetVIPServiceRecordRt : BaseListRt {


        [DataMember]
        public List<GetVIPServiceResult> GetVIPServiceData { get; set; }

        [DataMember]
        public List<GetVIPServiceDtlResult> GetVIPServiceDtlData { get; set; }

        [DataMember]
        public List<GetVIPServiceStaffResult> StaffData { get; set; }

        [DataMember]
        public List<GetVIPInTouchAgentIdentityResult> AgentIdentityData { get; set; }

        [DataMember]
        public char InsertUpdate_Mode { get; set; }

        [DataMember]
        public int CompNo { get; set; }


    }



}

