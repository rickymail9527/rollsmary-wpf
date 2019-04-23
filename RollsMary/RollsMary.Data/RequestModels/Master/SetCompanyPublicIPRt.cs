using RollsMary.Data.DataContext.MasterContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class SetCompanyPublicIPRt : BaseRt {

        [DataMember]
        public List<GetCompanyPublicIPResult> pData { get; set; }
    }
}