using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.CoreContext;

namespace RollsMary.Wcf.ResponseModels.Core {
     [DataContract]
    public class GetCurrencyRp : BaseRp {

         [DataMember]
         public List<GetCurrencyResult> wLst { get; set; }
    }
}