using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class LIMO_GetCustomerProfile_TelRt {
        [DataMember]
        public List<LIMO_GetCustomerProfile_Tel_Agent> pAgentList { get; set; }
      
    }

    public class LIMO_GetCustomerProfile_Tel_Agent {
        public string wAgentCodeIn { get; set; }
    }
}
