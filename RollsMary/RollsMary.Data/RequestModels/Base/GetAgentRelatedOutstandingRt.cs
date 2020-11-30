using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;
using RollsMary.Share.Models;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class GetAgentRelatedOutstandingRt : BaseRt {
        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long pCustomerRid { get; set; }
    }
}
