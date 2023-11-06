using RollsMary.WebAPI.SCM.DataContext;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SCM.Models.RequestModels {
    public class SetTelebetRollingRequestRt {
        public List<GetTelebetRollingRequestResult> pTelebetRollingRequestData { get; set; }
    }
}