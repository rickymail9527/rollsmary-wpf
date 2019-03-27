using RollsMary.Data.DataContext.ForeignDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Foreign {

    [DataContract]
    public class SetForeignTourRt : BaseRt {

        [DataMember]
        public List<GetForeignTourByRowIdResult> pData { get; set; }
    }
}