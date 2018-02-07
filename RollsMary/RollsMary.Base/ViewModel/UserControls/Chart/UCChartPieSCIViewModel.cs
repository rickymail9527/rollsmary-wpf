using SciChart.Charting.Common.Helpers;
using SciChart.Charting.Visuals;
using SciChart.Core.Extensions;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Collections.Specialized;
using System.ComponentModel;
using Brush = System.Windows.Media.Brush;

namespace RollsMary.Base.ViewModel.UserControls.Chart {
    public class UCChartPieSCIViewModel : ViewModelBase {


        public UCChartPieSCIViewModel() {


            //SegmentsDataCollection = new ObservableCollection<SCIPieModel>
            //{
            //    //_oneSelectedSegment,
            //    new SCIPieModel {Value = 46, Name = "Protein"},
            //    new SCIPieModel {Value = 36, Name = "Vegetables"},
            //    new SCIPieModel {Value = 30, Name = "Diary" },
            //    new SCIPieModel {Value = 18, Name = "Grains" },
            //    new SCIPieModel {Value = 10, Name = "Other" },
            //};

            //SelectedSegment = _oneSelectedSegment;

            SegmentSelectionCommand = new ActionCommand<NotifyCollectionChangedEventArgs>(OnSegmentSelectionExecute);
        }

        private void OnSegmentSelectionExecute(NotifyCollectionChangedEventArgs e) {
            if (!e.NewItems.IsNullOrEmptyList() && e.NewItems[0] != null) {
                SelectedSegment = (IPieSegmentViewModel)e.NewItems[0];
            }
        }


        private string _ChartTitle;
        public string ChartTitle {
            get { return _ChartTitle; }
            set {
                _ChartTitle = value;
            }
        }

        private int _ChartHeight;
        public int ChartHeight {
            get { return _ChartHeight; }
            set {
                _ChartHeight = value;
            }
        }

        private int _ChartWidth;
        public int ChartWidth {
            get { return _ChartWidth; }
            set {
                _ChartWidth = value;
            }
        }

        private ObservableCollection<IPieSegmentViewModel> _SegmentsDataCollection;
        public ObservableCollection<IPieSegmentViewModel> SegmentsDataCollection {
            get { return _SegmentsDataCollection; }
            set {
                _SegmentsDataCollection = value;
                RaisePropertyChanged("SegmentsDataCollection");
            }
        }


        private List<PieBrushesModel> _PieBrushesModelLst;
        public List<PieBrushesModel> PieBrushesModelLst {
            get { return _PieBrushesModelLst; }
            set {
                _PieBrushesModelLst = value;
            }
        }



        private IPieSegmentViewModel _selectedSegment;
        public IPieSegmentViewModel SelectedSegment {
            get { return _selectedSegment; }
            set {
                _selectedSegment = value;
                RaisePropertyChanged("SelectedSegment");

            }


        }

        public ActionCommand<NotifyCollectionChangedEventArgs> SegmentSelectionCommand { get; set; }



    }

    public class PieBrushesModel {
        public Brush Brush { get; set; }
    }

    public class SCIPieModel : IPieSegmentViewModel {

        private double _Value;
        private double _Percentage;
        private bool _IsSelected;
        private string _Name;
        private Brush _Fill;
        private Brush _Stroke;
        private string _SubDesc;
        private string _AgentLstStr;

        public double Value {
            get {
                return _Value;
            }
            set {
                _Value = value;
                OnPropertyChanged("Value");
            }
        }

        public double Percentage {
            get {
                return _Percentage;
            }
            set {
                _Percentage = value;
                OnPropertyChanged("Percentage");
            }
        }
        public bool IsSelected {
            get {
                return _IsSelected;
            }
            set {
                _IsSelected = value;
                OnPropertyChanged("IsSelected");
            }
        }
        public string Name {
            get {
                return _Name;
            }
            set {
                _Name = value;
                OnPropertyChanged("Name");
            }
        }
        public string SubDesc {
            get {
                return _SubDesc;
            }
            set {
                _SubDesc = value;
                OnPropertyChanged("SubDesc");
            }
        }

        public Brush Fill {
            get {
                return _Fill;
            }
            set {
                _Fill = value;
                OnPropertyChanged("Fill");
            }
        }
        public Brush Stroke {
            get {
                return _Stroke;
            }
            set {
                _Stroke = value;
                OnPropertyChanged("Stroke");
            }
        }

        public string AgentLstStr {
            get {
                return _AgentLstStr;
            }
            set {
                _AgentLstStr = value;
                OnPropertyChanged("AgentLstStr");
            }
        }

        public event PropertyChangedEventHandler PropertyChanged;

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }
    }
}

