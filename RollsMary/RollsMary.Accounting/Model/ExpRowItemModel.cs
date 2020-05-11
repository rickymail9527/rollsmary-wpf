using System.Collections.Generic;
using System.Linq;
using System.Collections.ObjectModel;
using GalaSoft.MvvmLight;

namespace RollsMary.Accounting.Model {
    public class ExpRowItemModel : ObservableObject {        
        public long wItemRid { get; set; }
        public string wItemCName { get; set; }

        private ObservableCollection<ExpColumnItemModel> _CompList = new ObservableCollection<ExpColumnItemModel>();
        public ObservableCollection<ExpColumnItemModel> CompList {
            get { return _CompList; }
            set { _CompList = value; }
        }

    }
}
