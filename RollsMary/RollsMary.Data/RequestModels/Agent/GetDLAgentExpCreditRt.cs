using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Agent{
    [DataContract]
    public class GetDLAgentExpCreditRt : BaseRt{

        [DataMember]
        public string pUpLvlAgentCodeIn { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
