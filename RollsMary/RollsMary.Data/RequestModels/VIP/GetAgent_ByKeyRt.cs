using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.VIP {
    public class GetAgent_ByKeyRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

    }
}
