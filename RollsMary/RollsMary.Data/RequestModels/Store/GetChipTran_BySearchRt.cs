using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Store {
    [DataContract]
    public class GetChipTran_BySearchRt : BaseListRt {
        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public string pAgentCName { get; set; }

        [DataMember]
        public string pAgentEName { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

    }
}
