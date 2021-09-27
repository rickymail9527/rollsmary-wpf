using RollsMary.Data.DataContext.MarketingContext;
using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing
{

        [DataContract]
        public class SetReturnMCommSetUsrRp : BaseListRp
        {

            [DataMember]
            public List<SetReturnMCommSetUsrResult> wLst { get; set; }
        }
}