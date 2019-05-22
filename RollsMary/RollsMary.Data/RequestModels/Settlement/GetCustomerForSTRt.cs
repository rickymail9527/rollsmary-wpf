using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetCustomerForSTRt : BaseRt {

        [DataMember]
        public long? pCustomerRid { get; set; }
    }
}