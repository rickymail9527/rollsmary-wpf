using RollsMary.Data.DataContext.RollingContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Rolling {
    [DataContract]
    public class SetAgentExtRt : BaseListRt {

        [DataMember]
        public List<GetAgentExtByAgentCodeIn_RollingResult> pData { get; set; }
    }
}
