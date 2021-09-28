using System.Collections.Generic;
using System.Linq;
using System.Collections.ObjectModel;
using GalaSoft.MvvmLight;

namespace RollsMary.Accounting.Model {
    public class IncomeRowItemModel : ObservableObject {        
        public long wItemRid { get; set; }
        public string wItemCName { get; set; }

        private ObservableCollection<IncomeColumnItemModel> _CompList = new ObservableCollection<IncomeColumnItemModel>();
        public ObservableCollection<IncomeColumnItemModel> CompList {
            get { return _CompList; }
            set { _CompList = value; }
        }

    }
}
