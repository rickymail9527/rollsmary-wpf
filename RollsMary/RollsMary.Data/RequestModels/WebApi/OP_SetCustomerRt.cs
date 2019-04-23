using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class OP_SetCustomerRt : BaseRt {

        [DataMember]
        public string pXMLStr { get; set; }

        [DataMember]
        public char pRtnTable { get; set; }





    }
}