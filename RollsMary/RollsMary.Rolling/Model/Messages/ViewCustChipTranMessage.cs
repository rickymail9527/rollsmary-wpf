using RollsMary.Base.Model;
using RollsMary.Rolling.RollingService;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RollsMary.Share.Models;

namespace RollsMary.Rolling.Model.Messages {
    public class ViewCustChipTranMessage : ModelBase {
        public List<GetCounterCustChipTranResult> pCounterCustChipTranData { get; set; }
    }
}
