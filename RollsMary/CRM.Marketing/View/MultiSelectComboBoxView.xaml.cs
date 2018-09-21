using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Text;
using System.Windows;
using System.Windows.Controls;

namespace CRM.Marketing.View {

    public partial class MultiSelectComboBoxView : UserControl {
        private ObservableCollection<Node> _nodeList;
        public MultiSelectComboBoxView() {
            InitializeComponent();
            _nodeList = new ObservableCollection<Node>();
        }

        #region Dependency Properties

        public static readonly DependencyProperty ItemsSourceProperty =
             DependencyProperty.Register("ItemsSource", typeof(Dictionary<string, object>), typeof(MultiSelectComboBoxView), new FrameworkPropertyMetadata(null,
        new PropertyChangedCallback(MultiSelectComboBoxView.OnItemsSourceChanged)));

        public static readonly DependencyProperty SelectedItemsProperty =
         DependencyProperty.Register("SelectedItems", typeof(Dictionary<string, object>), typeof(MultiSelectComboBoxView), new FrameworkPropertyMetadata(null,
     new PropertyChangedCallback(MultiSelectComboBoxView.OnSelectedItemsChanged)));

        public static readonly DependencyProperty TextProperty =
           DependencyProperty.Register("Text", typeof(string), typeof(MultiSelectComboBoxView), new UIPropertyMetadata(string.Empty));

        public static readonly DependencyProperty DefaultTextProperty =
            DependencyProperty.Register("DefaultText", typeof(string), typeof(MultiSelectComboBoxView), new UIPropertyMetadata(string.Empty));



        public Dictionary<string, object> ItemsSource {
            get { return (Dictionary<string, object>)GetValue(ItemsSourceProperty); }
            set {
                SetValue(ItemsSourceProperty, value);
            }
        }

        public Dictionary<string, object> SelectedItems {
            get { return (Dictionary<string, object>)GetValue(SelectedItemsProperty); }
            set {
                SetValue(SelectedItemsProperty, value);
            }
        }

        public string Text {
            get { return (string)GetValue(TextProperty); }
            set { SetValue(TextProperty, value); }
        }

        public string DefaultText {
            get { return (string)GetValue(DefaultTextProperty); }
            set { SetValue(DefaultTextProperty, value); }
        }
        #endregion

        #region Events
        private static void OnItemsSourceChanged(DependencyObject d, DependencyPropertyChangedEventArgs e) {
            MultiSelectComboBoxView control = (MultiSelectComboBoxView)d;
            control.DisplayInControl();
        }

        private static void OnSelectedItemsChanged(DependencyObject d, DependencyPropertyChangedEventArgs e) {
            MultiSelectComboBoxView control = (MultiSelectComboBoxView)d;
            control.SelectNodes();
            control.SetText();
        }

        private void CheckBox_Click(object sender, RoutedEventArgs e) {
            CheckBox clickedBox = (CheckBox)sender;

            SetSelectedItems();

        }
        #endregion


        #region Methods
        private void SelectNodes() {
            foreach (var node in _nodeList)
                node.IsSelected = false;

            if (SelectedItems != null) {
                foreach (KeyValuePair<string, object> keyValue in SelectedItems) {
                    Node node = _nodeList.FirstOrDefault(i => i.Title == keyValue.Key);
                    if (node != null)
                        node.IsSelected = true;
                }
            }
        }

        private void SetSelectedItems() {
            SelectedItems?.Clear();
            var _selectedItems = new Dictionary<string, object>();
            foreach (Node node in _nodeList) {
                if (node.IsSelected) {
                    if (this.ItemsSource.Count > 0)
                        _selectedItems.Add(node.Title, this.ItemsSource[node.Title]);
                }
            }
            SelectedItems = _selectedItems;
        }

        private void DisplayInControl() {
            _nodeList.Clear();

            foreach (KeyValuePair<string, object> keyValue in this.ItemsSource) {
                Node node = new Node(keyValue.Key);
                _nodeList.Add(node);
            }
            MultiSelectCombo.ItemsSource = _nodeList;
        }

        private void SetText() {
            if (this.SelectedItems != null) {
                StringBuilder displayText = new StringBuilder();
                foreach (Node s in _nodeList) {
                    if (s.IsSelected == true) {
                        displayText.Append(s.Title);
                        displayText.Append(',');
                    }
                }
                this.Text = displayText.ToString().TrimEnd(new char[] { ',' });
            } else {
                this.Text = null;
            }
            // set DefaultText if nothing else selected
            if (string.IsNullOrEmpty(this.Text)) {
                this.Text = this.DefaultText;
            }
        }


        #endregion
    }

    public class Node : INotifyPropertyChanged {

        private string _title;
        private bool _isSelected;
        #region ctor
        public Node(string title) {
            Title = title;
        }
        #endregion

        #region Properties
        public string Title {
            get {
                return _title;
            }
            set {
                _title = value;
                NotifyPropertyChanged("Title");
            }
        }
        public bool IsSelected {
            get {
                return _isSelected;
            }
            set {
                _isSelected = value;
                NotifyPropertyChanged("IsSelected");
            }
        }
        #endregion

        public event PropertyChangedEventHandler PropertyChanged;
        protected void NotifyPropertyChanged(string propertyName) {
            if (PropertyChanged != null) {
                PropertyChanged(this, new PropertyChangedEventArgs(propertyName));
            }
        }

    }
}
