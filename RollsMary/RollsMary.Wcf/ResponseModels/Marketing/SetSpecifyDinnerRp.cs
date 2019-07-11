using RollsMary.Data.DataContext.MarketingContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class SetSpecifyDinnerRp : BaseRp {

        [DataMember]
        public GetSpecifyDinnerResult wResult { get; set; }
    }
}