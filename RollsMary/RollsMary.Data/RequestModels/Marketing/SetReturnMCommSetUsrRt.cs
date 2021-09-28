using RollsMary.Data.DataContext.MarketingContext;
using RollsMary.Data.DataContext.MasterContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing
{

    [DataContract]
    public class SetReturnMCommSetUsrRt : BaseRt
    {

        [DataMember]
        public List<GetReturnMCommSetUsrResult> pData { get; set; }
    }
}