using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetCustomerByTelbCustIdOrRIdRt : BaseRt {

        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public string pCustID { get; set; }
    }
}