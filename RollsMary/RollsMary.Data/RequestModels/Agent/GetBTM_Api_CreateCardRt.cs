

using RollsMary.Data.DataContext.AgentContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetBTM_Api_CreateCardRt : BaseListRt {

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCardNo { get; set; }
        [DataMember]
        public string pAgentCode { get; set; }
        [DataMember]
        public string pAgentLevel { get; set; }
        [DataMember]
        public string pType { get; set; }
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
        public DateTime? pBirthday { get; set; }
        [DataMember]
        public string pTelCountryCode { get; set; }
        [DataMember]
        public string pTelNum { get; set; }
        [DataMember]
        public decimal pCredit { get; set; }
        [DataMember]
        public string pIDNo { get; set; }
        [DataMember]
        public string pConsumptionMethod { get; set; }
        [DataMember]
        public string pSendSMS { get; set; }
        [DataMember]
        public string pCompNo { get; set; }
        [DataMember]
        public string pIsActive { get; set; }       


    }
}
