using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetIOUTran_ByGuidRt : BaseRt {

        [DataMember]
        public string pGuid { get; set; }
    }
}