using Rollsmary.WebAPI.Lyncson.DataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.Lyncson.RequestModels {

    [DataContract]
    public class SetLyncsonReportRt : BaseRt {

        [DataMember]
        public List<GetLyncsonReportResult> pLst { get; set; }
    }
}