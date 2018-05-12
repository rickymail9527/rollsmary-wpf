using RollsMary.Base.Model;
using RollsMary.Rolling.RollingService;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RollsMary.Share.Models;

namespace RollsMary.Rolling.Model.Messages {
    public class ViewChipTranMessage : ModelBase{
        public List<GetCounterChipTranResult> pCounterChipTran { get; set; }

        public List<GetCounterChipTranV2Result> pCounterChipTranV2 { get; set; }
        public bool pIsV2 { get; set; }
    }
}
