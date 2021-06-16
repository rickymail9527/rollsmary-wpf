using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    public class GetMthEndCurrListRt {

        [DataMember]
        public string pYearMth { get; set; }

    }
}
