using RollsMary.Data.DataContext.AgentContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetBTM_Api_EmptyCardRt : BaseListRt {

        [DataMember]
        public string pLineGrp { get; set; }
        [DataMember]
        public string pMemberCardType { get; set; }
        [DataMember]
        public string pMemberCardLevel { get; set; }
    }
}
