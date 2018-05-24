using RollsMary.Data.DataContext.MarketingContext;
using RollsMary.Data.DataContext.MasterContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing
{

    [DataContract]
    public class SetEReturnMCommSetRt : BaseRt
    {

        [DataMember]
        public List<GetReturnMCommSetResult> pData { get; set; }
    }
}