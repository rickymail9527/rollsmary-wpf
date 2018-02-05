using System.Collections.Generic;
using System.Linq;
using System.Collections.ObjectModel;
using GalaSoft.MvvmLight;

namespace RollsMary.Accounting.Model {
    public class MiscRowItemModel : ObservableObject {

        public int wCompNo { get; set; }
        public string wCurrCode { get; set; }

        public string wCompName { get; set; }      

        private ObservableCollection<MiscColumnItemModel> _ItemList = new ObservableCollection<MiscColumnItemModel>();
        public ObservableCollection<MiscColumnItemModel> ItemList {
            get { return _ItemList; }
            set { _ItemList = value; }
        }

    }
}
