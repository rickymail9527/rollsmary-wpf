using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetCurrencyRt : BaseRt {

        [DataMember]
        public string pCurrCode { get; set; }
    }
}