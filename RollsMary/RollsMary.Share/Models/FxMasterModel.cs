using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Share.Models {
  public  class FxMasterModel {
        public int RowID { get; set; }

        public string wCurrCode { get; set; }

        public string wCurrDesc { get; set; }

        public long? wUpdBy { get; set; }

        public DateTime? wUpdDt { get; set; }
    }
}
