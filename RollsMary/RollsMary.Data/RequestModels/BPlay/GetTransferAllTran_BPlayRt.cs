using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.BPlay {

    [DataContract]
    public class GetTransferAllTran_BPlayRt : BaseRt {

        [DataMember]
        public string pGuid { get; set; }
    }
}