using RollsMary.Base.Model;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RollsMary.Share.Models;

namespace RollsMary.Rolling.Model.Messages {
    public class CounterBalSettleMessage : ModelBase{
        public string pShowType { get; set; }
        public string pVersion { get; set; }
    }
}
