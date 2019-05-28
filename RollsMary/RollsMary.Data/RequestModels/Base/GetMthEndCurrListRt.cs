using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetMthEndCurrListRt : BaseRt {

        [DataMember]
        public string pYearMth { get; set; }
    }
}