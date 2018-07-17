using RollsMary.Data.DataContext.MarketingContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class SetKPIReturnMCommSetRp : BaseRp {

        [DataMember]
        public SetKPIReturnMCommSetResult wResult { get; set; }
    }
}