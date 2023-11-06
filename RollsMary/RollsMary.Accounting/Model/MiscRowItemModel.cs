using GalaSoft.MvvmLight;
using System.Collections.ObjectModel;

namespace RollsMary.Accounting.Model {
    public class MiscRowItemModel : ObservableObject {

        public long wItemRid { get; set; }

        public string wItemCName { get; set; }

        public int wCompNo { get; set; }
        public string wCurrCode { get; set; }

        public string wCompName { get; set; }

        private ObservableCollection<MiscColumnItemModel> _ItemList = new ObservableCollection<MiscColumnItemModel>();
        public ObservableCollection<MiscColumnItemModel> ItemList {
            get { return _ItemList; }
            set { _ItemList = value; }
        }

        private ObservableCollection<MiscColumnItemModel> _CompList = new ObservableCollection<MiscColumnItemModel>();
        public ObservableCollection<MiscColumnItemModel> CompList {
            get { return _CompList; }
            set { _CompList = value; }
        }

    }
}
