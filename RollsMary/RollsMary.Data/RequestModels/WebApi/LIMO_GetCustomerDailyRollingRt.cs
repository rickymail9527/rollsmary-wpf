using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class LIMO_GetCustomerDailyRollingRt {
        [DataMember]
        public string AgentId { get; set; }
        [DataMember]
        public DateTime? StartDatetime { get; set; }
    }
}
