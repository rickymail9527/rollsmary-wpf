using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetCommissionCardRt : BaseRt {

        [DataMember]
        public string pYearMth { get; set; }
    }
}