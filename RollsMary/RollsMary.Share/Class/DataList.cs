using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Collections.Specialized;
using System.ComponentModel;
using System.Linq;
using System.Reflection;

using System.Xml.Serialization;



namespace RollsMary.Share.Global {

    public class DataList<T> : ObservableCollection<T> where T : INotifyPropertyChanged {
        private ObservableCollection<T> OrgList = new ObservableCollection<T>();

        public DataList() {
        }

        public DataList(IEnumerable<T> collection) {
            this.Clear();
            OrgList.Clear();
            foreach (var item in collection) {
                this.Add(item);
                OrgList.Add((T)Utils.CloneObject(item));
            }
        }

        public DataList(List<T> collection) {
            this.Clear();
            OrgList.Clear();
            foreach (var item in collection) {
                this.Add(item);
                OrgList.Add((T)Utils.CloneObject(item));
            }
        }

        public DataList(ObservableCollection<T> collection) {
            this.Clear();
            OrgList.Clear();
            foreach (var item in collection) {
                this.Add(item);
                OrgList.Add((T)Utils.CloneObject(item));
            }
        }

        public DataList<T> GetChange() {
            DataList<T> _Rtnlst = new DataList<T>();

            if (this.Count > 0) {
                foreach (T item in this) {
                    PropertyInfo _prop = item.GetType().GetProperty("RecordState");
                    long _TmpRowID = (long)(item.GetType().GetProperty("RowID").GetValue(item, null) ?? 0);

                    //Insert
                    if (_TmpRowID == 0) {
                        _prop.SetValue(item, "I", null);
                        continue;
                    }

                    //Update
                    if (OrgList.Where(q => (long)q.GetType().GetProperty("RowID").GetValue(q, null) == _TmpRowID).Any()) {
                        PropertyInfo[] _properties = item.GetType().GetProperties();
                        foreach (PropertyInfo _propCompare in _properties) {
                            if (_propCompare.Name != "RecordState" && _propCompare.Name != "RowID") {
                                object a = item.GetType().GetProperty(_propCompare.Name).GetValue(item, null);
                                object b = OrgList.Where(q => (long)q.GetType().GetProperty("RowID").GetValue(q, null) == _TmpRowID)
                                    .Select(s => s.GetType().GetProperty(_propCompare.Name).GetValue(s, null)).FirstOrDefault();

                                if (!object.Equals(a, b)) {
                                    _prop.SetValue(item, "U", null);
                                    continue;
                                }
                            }
                        }
                    }
                }

                _Rtnlst = new DataList<T>(this.Where(q => (q.GetType().GetProperty("RecordState").GetValue(q) ?? "").ToString() != "N"));
            }

            //Delete
            foreach (T item in OrgList) {
                List<long> _idList = this.Select(s => (long)s.GetType().GetProperty("RowID").GetValue(s, null)).ToList();
                long _TmpRowID = (long)(item.GetType().GetProperty("RowID").GetValue(item, null) ?? 0);

                if (!_idList.Contains(_TmpRowID) && _TmpRowID != 0) {
                    item.GetType().GetProperty("RecordState").SetValue(item, "D");
                    _Rtnlst.Add(item);

                    continue;
                }
            }

            return _Rtnlst;
        }

        //ignoreList這個是用來忽略某些屬性改變
        public DataList<T> GetChangeOnIgnore(List<string> ignoreList) {
            DataList<T> _Rtnlst = new DataList<T>();

            if (this.Count > 0) {
                foreach (T item in this) {
                    PropertyInfo _prop = item.GetType().GetProperty("RecordState");
                    long _TmpRowID = (long)(item.GetType().GetProperty("RowID").GetValue(item, null) ?? 0);

                    //Insert
                    if (_TmpRowID == 0) {
                        _prop.SetValue(item, "I", null);
                        continue;
                    }

                    //Update
                    if (OrgList.Where(q => (long)q.GetType().GetProperty("RowID").GetValue(q, null) == _TmpRowID).Any()) {
                        PropertyInfo[] _properties = item.GetType().GetProperties();
                        foreach (PropertyInfo _propCompare in _properties) {
                            if (_propCompare.Name != "RecordState" && _propCompare.Name != "RowID" && (ignoreList == null || (!ignoreList.Contains(_propCompare.Name)))) {
                                object a = item.GetType().GetProperty(_propCompare.Name).GetValue(item, null);
                                object b = OrgList.Where(q => (long)q.GetType().GetProperty("RowID").GetValue(q, null) == _TmpRowID)
                                    .Select(s => s.GetType().GetProperty(_propCompare.Name).GetValue(s, null)).FirstOrDefault();

                                if (!object.Equals(a, b)) {
                                    _prop.SetValue(item, "U", null);
                                    continue;
                                }
                            }
                        }
                    }
                }

                _Rtnlst = new DataList<T>(this.Where(q => (q.GetType().GetProperty("RecordState").GetValue(q) ?? "N").ToString() != "N"));
            }

            //Delete
            foreach (T item in OrgList) {
                List<long> _idList = this.Select(s => (long)s.GetType().GetProperty("RowID").GetValue(s, null)).ToList();
                long _TmpRowID = (long)(item.GetType().GetProperty("RowID").GetValue(item, null) ?? 0);

                if (!_idList.Contains(_TmpRowID) && _TmpRowID != 0) {
                    item.GetType().GetProperty("RecordState").SetValue(item, "D");
                    _Rtnlst.Add(item);

                    continue;
                }
            }

            return _Rtnlst;
        }

        public bool HasChange() {
            return GetChange().Count > 0;
        }

        protected override void OnCollectionChanged(NotifyCollectionChangedEventArgs e) {
            Unsubscribe(e.OldItems);
            Subscribe(e.NewItems);
            base.OnCollectionChanged(e);
        }

        protected override void ClearItems() {
            if (this != null) {
                foreach (T element in this)
                    element.PropertyChanged += ContainedElementChanged;
            }
            base.ClearItems();
        }

        private void Subscribe(IList iList) {
            if (iList != null) {
                foreach (T element in iList)
                    element.PropertyChanged += ContainedElementChanged;
            }
        }

        private void Unsubscribe(IList iList) {
            if (iList != null) {
                foreach (T element in iList)
                    element.PropertyChanged -= ContainedElementChanged;
            }
        }

        private void ContainedElementChanged(object sender, PropertyChangedEventArgs e) {
            OnPropertyChanged(e);
            RaiseItemPropertyChanged(sender, e.PropertyName);
        }

        protected override void OnPropertyChanged(PropertyChangedEventArgs e) {
            base.OnPropertyChanged(e);
        }

        public event PropertyChangedEventHandler ItemPropertyChanged;
        protected void RaiseItemPropertyChanged(object sender, string propertyName) {
            System.ComponentModel.PropertyChangedEventHandler ItemPropertyChanged = this.ItemPropertyChanged;
            if ((ItemPropertyChanged != null)) {
                ItemPropertyChanged(sender, new System.ComponentModel.PropertyChangedEventArgs(propertyName));
            }
        }

    }

    [XmlRoot("DocumentElement")]
    public class SettingLst {
        public SettingLst() { Items = new List<WPFClientSetting>(); }
        [XmlElement("Setting")]
        public List<WPFClientSetting> Items { get; set; }
    }

    public class WPFClientSetting {
        [XmlElement("ENDPOINT")]
        public string WCFEndPoint { get; set; }
        [XmlElement("FIXCURRCODE")]
        public string MainCurrCode { get; set; }
        [XmlElement("CAGECODEIN")]
        public string CageCodeIn { get; set; }
        [XmlElement("ISCOUNTER")]
        public string IsCounter { get; set; }
        [XmlElement("TELNO")]
        public int TelExtNo { get; set; }
        [XmlElement("CRMCOUNTERRID")]
        public long CRMCounterRid { get; set; }

        [XmlElement("DEVICEID")]
        public string wDevice { get; set; }
    }

    [XmlRoot("DocumentElement")]
    public class SiteSettingLst {
        public SiteSettingLst() { Items = new List<WPFClientSiteSetting>(); }
        [XmlElement("Setting")]
        public List<WPFClientSiteSetting> Items { get; set; }
    }

    public class WPFClientSiteSetting {
        [XmlElement("ENDPOINT")]
        public string WCFEndPoint { get; set; }
        [XmlElement("COMPNO")]
        public int CompNo { get; set; }
        [XmlElement("CAGECODEIN")]
        public string CageCodeIn { get; set; }
    }
}