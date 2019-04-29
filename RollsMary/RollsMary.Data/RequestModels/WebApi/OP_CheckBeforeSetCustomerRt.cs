using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class OP_CheckBeforeSetCustomerRt : BaseRt {

        [DataMember]
        public string pXMLStr { get; set; }


    }
}