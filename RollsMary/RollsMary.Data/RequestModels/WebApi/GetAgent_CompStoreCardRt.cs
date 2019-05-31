using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetAgent_CompStoreCardRt : BaseRt {

        [DataMember]
        public int pCompNo { get; set; }
    }
}