using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class SetNegativeStoreSendEmailRt : BaseRt {
        [DataMember]
        public string pAgentCode_Display { get; set; }

        [DataMember]
        public string pCName { get; set; }

        [DataMember]
        public decimal wStoreNegativeAmt_Orign { get; set; }

        [DataMember]
        public decimal wStoreNegativeAmt { get; set; }

        [DataMember]
        public long? pUpdBy { get; set; }

        [DataMember]
        public long? pAuthoize { get; set; }
    }
}
