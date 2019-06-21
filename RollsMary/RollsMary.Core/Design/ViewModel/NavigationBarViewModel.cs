using System.Collections.Generic;
using System.Collections.ObjectModel;

using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;

namespace RollsMary.Core.ViewModel.Design {

    public class NavigationBarViewModel : ViewModelBase {

        public ObservableCollection<NavigationItemModel> NavigationItemDataList {
            get {
                List<NavigationItemModel> _list = new List<NavigationItemModel>();
                _list.Add(new NavigationItemModel() { Title = "測試1" });
                _list.Add(new NavigationItemModel() { Title = "測試2" });
                _list.Add(new NavigationItemModel() { Title = "測試3" });

                return new ObservableCollection<NavigationItemModel>(_list);
            }
        }
    }
}