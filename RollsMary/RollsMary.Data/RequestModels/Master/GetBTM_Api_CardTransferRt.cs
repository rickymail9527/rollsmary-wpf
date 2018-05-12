

using RollsMary.Data.DataContext.AgentContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Master {
    [DataContract]
    public class GetBTM_Api_CardTransferRt : BaseListRt {


        [DataMember]
        public string pCardType { get; set; }
        [DataMember]
        public string pCardNo { get; set; }
        

    }
}
