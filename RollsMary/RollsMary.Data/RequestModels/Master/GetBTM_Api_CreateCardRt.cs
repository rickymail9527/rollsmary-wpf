

using RollsMary.Data.DataContext.AgentContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Master {
    [DataContract]
    public class GetBTM_Api_CreateCardRt : BaseListRt {


        [DataMember]
        public string pCardType { get; set; }
        [DataMember]
        public string pLastName { get; set; }
        [DataMember]
        public string pFirstNname { get; set; }
        [DataMember]
        public string pEngLastName { get; set; }
        [DataMember]
        public string pEngFirstName { get; set; }
        [DataMember]
        public string pTelCountryCode { get; set; }
        [DataMember]
        public string pTelNum { get; set; }
        [DataMember]
        public string pGender { get; set; }       


    }
}
