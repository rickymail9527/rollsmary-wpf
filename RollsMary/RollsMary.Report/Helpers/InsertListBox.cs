using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Report.Helpers {
    public class InsertListBox : InsertBase {
        public List<Option> wListBoxOption { get; set; }

        public Option wSelectOption { get; set; }
    }
}
