using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;

namespace RollsMary.Rolling.Model {
    public class RollingConfirmModel : Share.Models.ModelBase{

        public string wRollingCard { get; set; }

        public string wCName { get; set; }

        public string wCurrCode { get; set; }

        public decimal wRolling { get; set; }

        public string wRemark { get; set; }

        public bool wIsKey { get; set; }

    }
}
