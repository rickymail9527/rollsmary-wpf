using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class LIMO_GetCustomerProfileRt {
        [DataMember]
        public DateTime? FromDatetime { get; set; }
        [DataMember]
        public DateTime? ToDatetime { get; set; }
    }
}
