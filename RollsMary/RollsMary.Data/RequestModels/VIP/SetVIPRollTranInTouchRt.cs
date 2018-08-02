using RollsMary.Data.DataContext.VIPContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.VIP {
    public class SetVIPRollTranInTouchRt : BaseListRt {


        [DataMember]
        public List<GetVIPRollTranInTouchResult> RollTranInTouchData { get; set; }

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
