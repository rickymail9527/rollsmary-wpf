using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetEliUoEliteCustomerIOUPerCompanyRt : BaseListRt {

        [DataMember]
        public string pEliteCodeIn { get; set; }

        [DataMember]
        public DateTime? pData { get; set; }
    }
}