using System;
using System.Text.RegularExpressions;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;

namespace RollsMary.Share.CRM.Controls {
    [TemplatePart(Name = "PART_CurrentPageNumber", Type = typeof(TextBox))]
    [TemplatePart(Name = "PART_PageSize", Type = typeof(TextBox))]
    [TemplatePart(Name = "PART_FirstPage", Type = typeof(Button))]
    [TemplatePart(Name = "PART_LastPage", Type = typeof(Button))]
    [TemplatePart(Name = "PART_PreviousPage", Type = typeof(Button))]
    [TemplatePart(Name = "PART_NextPage", Type = typeof(Button))]
    public class PageNavigator : Control {
        private TextBox pageNumeber = null;
        private TextBox pageSize = null;
        private Button firstPage = null;
        private Button lastPage = null;
        private Button previousPage = null;
        private Button nextPage = null;

        static PageNavigator() {
            DefaultStyleKeyProperty.OverrideMetadata(typeof(PageNavigator), new FrameworkPropertyMetadata(typeof(PageNavigator)));
        }

        public override void OnApplyTemplate() {
            base.OnApplyTemplate();

            this.pageNumeber = this.GetTemplateChild("PART_CurrentPageNumber") as TextBox;
            this.pageSize = this.GetTemplateChild("PART_PageSize") as TextBox;
            this.firstPage = this.GetTemplateChild("PART_FirstPage") as Button;
            this.lastPage = this.GetTemplateChild("PART_LastPage") as Button;
            this.previousPage = this.GetTemplateChild("PART_PreviousPage") as Button;
            this.nextPage = this.GetTemplateChild("PART_NextPage") as Button;

            if (this.pageNumeber != null) {
                // 只能輸入數字
                this.pageNumeber.PreviewTextInput += (sender, e) => {
                    int page = 0;
                    e.Handled = !(Regex.IsMatch(e.Text, @"^\d+$") && int.TryParse(e.Text, out page));
                };
                // Enter確認觸發事件
                this.pageNumeber.KeyUp += (sender, e) => {
                    if (e.Key == Key.Enter) {
                        int num = 0;
                        if (string.IsNullOrWhiteSpace(this.pageNumeber.Text) || !int.TryParse(this.pageNumeber.Text, out num) || num <= 0) {
                            this.CurrentPageNumber = 1;
                            this.pageNumeber.Text = "1";
                        } else {
                            this.CurrentPageNumber = num;
                        }

                        this.pageNumeber.SelectionStart = this.pageNumeber.Text.Length;
                    }
                };
                // IsFocused = true光標位置
                this.pageNumeber.GotFocus += (sender, e) => {
                    this.pageNumeber.SelectionStart = this.pageNumeber.Text.Length;
                };
                // IsFocused = false, Text為空自動置1
                this.pageNumeber.LostFocus += (sender, e) => {
                    int num = 0;
                    if (string.IsNullOrWhiteSpace(this.pageNumeber.Text) || !int.TryParse(this.pageNumeber.Text, out num) || num <= 0) {
                        this.CurrentPageNumber = 1;
                        this.pageNumeber.Text = "1";
                    }
                };
            }

            if (this.pageSize != null) {
                // 只能輸入數字
                this.pageSize.PreviewTextInput += (sender, e) => {
                    int size = 0;
                    e.Handled = !(Regex.IsMatch(e.Text, @"^\d+$") && int.TryParse(e.Text, out size));
                };
                // Enter確認觸發事件
                this.pageSize.KeyUp += (sender, e) => {
                    if (e.Key == Key.Enter) {
                        int size = 0;
                        if (string.IsNullOrWhiteSpace(this.pageSize.Text) || !int.TryParse(this.pageSize.Text, out size) || size <= 0) {
                            this.PageSize = 1;
                            this.pageSize.Text = "1";
                        } else {
                            this.PageSize = size;
                        }

                        this.pageSize.SelectionStart = this.pageSize.Text.Length;
                    }
                };
                // IsFocused = true光標位置
                this.pageSize.GotFocus += (sender, e) => {
                    this.pageSize.SelectionStart = this.pageSize.Text.Length;
                };
                // IsFocused = false, Text為空自動置1
                this.pageSize.LostFocus += (sender, e) => {
                    int size = 0;
                    if (string.IsNullOrWhiteSpace(this.pageSize.Text) || !int.TryParse(this.pageSize.Text, out size) || size <= 0) {
                        this.PageSize = 1;
                        this.pageSize.Text = "1";
                    }
                };
            }

            if (this.firstPage != null) {
                this.firstPage.IsEnabled = this.CurrentPageNumber > 1;
                this.firstPage.Click += (sender, e) => this.CurrentPageNumber = 1;
            }

            if (this.lastPage != null) {
                this.lastPage.IsEnabled = this.CurrentPageNumber < this.TotalPageNumber;
                this.lastPage.Click += (sender, e) => this.CurrentPageNumber = this.TotalPageNumber;
            }

            if (this.previousPage != null) {
                this.previousPage.IsEnabled = this.CurrentPageNumber > 1;
                this.previousPage.Click += (sender, e) => this.CurrentPageNumber--;
            }

            if (this.nextPage != null) {
                this.nextPage.IsEnabled = this.CurrentPageNumber < this.TotalPageNumber;
                this.nextPage.Click += (sender, e) => this.CurrentPageNumber++;
            }
        }

        public static readonly DependencyProperty TotalRecordNumberProperty = DependencyProperty.Register("TotalRecordNumber", typeof(int), typeof(PageNavigator),
            new FrameworkPropertyMetadata(0, (sender, e) => {
                var pn = (sender as PageNavigator);
                // 頁碼總數
                pn.TotalPageNumber = (int)Math.Ceiling((int)e.NewValue * 1.0 / pn.PageSize);
            }), new ValidateValueCallback(value => (int)value >= 0));
        public int TotalRecordNumber {
            get { return (int)this.GetValue(TotalRecordNumberProperty); }
            set { this.SetValue(TotalRecordNumberProperty, value); }
        }

        public static readonly DependencyProperty PageSizeProperty = DependencyProperty.Register("PageSize", typeof(int), typeof(PageNavigator),
            new FrameworkPropertyMetadata(10, (sender, e) => {
                var pn = (sender as PageNavigator);
                // 頁碼總數
                pn.TotalPageNumber = (int)Math.Ceiling(pn.TotalRecordNumber * 1.0 / (int)e.NewValue);
            }) { BindsTwoWayByDefault = true }, new ValidateValueCallback(value => (int)value > 0));
        public int PageSize {
            get { return (int)this.GetValue(PageSizeProperty); }
            set { this.SetValue(PageSizeProperty, value); }
        }

        public static readonly DependencyProperty CurrentPageNumberProperty = DependencyProperty.Register("CurrentPageNumber", typeof(int), typeof(PageNavigator),
            new FrameworkPropertyMetadata(0, (sender, e) => {
                var pn = (sender as PageNavigator);
                int oldPage = (int)e.OldValue;
                int newPage = (int)e.NewValue;
                // 當前頁碼大於總頁碼，報出異常
                if (newPage > pn.TotalPageNumber && pn.TotalPageNumber > 0) {
                    pn.CurrentPageNumber = pn.TotalPageNumber;
                    if (pn.pageNumeber != null) {
                        pn.pageNumeber.Text = pn.CurrentPageNumber.ToString();
                        pn.pageNumeber.SelectionStart = pn.pageNumeber.Text.Length;
                    }
                } else if (newPage == 0 && pn.TotalPageNumber > 0) {
                    pn.CurrentPageNumber = 1;
                    if (pn.pageNumeber != null) {
                        pn.pageNumeber.Text = pn.CurrentPageNumber.ToString();
                        pn.pageNumeber.SelectionStart = pn.pageNumeber.Text.Length;
                    }
                } else {
                    if (pn.firstPage != null)
                        pn.firstPage.IsEnabled = newPage > 1;

                    if (pn.lastPage != null)
                        pn.lastPage.IsEnabled = newPage < pn.TotalPageNumber;

                    if (pn.previousPage != null)
                        pn.previousPage.IsEnabled = newPage > 1;

                    if (pn.nextPage != null)
                        pn.nextPage.IsEnabled = newPage < pn.TotalPageNumber;

                    pn.RaiseEvent(new PageChangedEventArgs(oldPage, newPage) { RoutedEvent = PageChangedEvent, Source = pn });
                }
            }) { BindsTwoWayByDefault = true }, new ValidateValueCallback(value => (int)value >= 0));
        public int CurrentPageNumber {
            get { return (int)this.GetValue(CurrentPageNumberProperty); }
            set { this.SetValue(CurrentPageNumberProperty, value); }
        }

        public static readonly DependencyProperty TotalPageNumberProperty = DependencyProperty.Register("TotalPageNumber", typeof(int), typeof(PageNavigator),
            new FrameworkPropertyMetadata(0, (sender, e) => {
                var pn = (sender as PageNavigator);

                if (pn.firstPage != null)
                    pn.firstPage.IsEnabled = pn.CurrentPageNumber > 1;

                if (pn.lastPage != null)
                    pn.lastPage.IsEnabled = pn.CurrentPageNumber < pn.TotalPageNumber;

                if (pn.previousPage != null)
                    pn.previousPage.IsEnabled = pn.CurrentPageNumber > 1;

                if (pn.nextPage != null)
                    pn.nextPage.IsEnabled = pn.CurrentPageNumber < pn.TotalPageNumber;
            }), new ValidateValueCallback(value => (int)value >= 0));
        public int TotalPageNumber {
            get { return (int)this.GetValue(TotalPageNumberProperty); }
            private set { this.SetValue(TotalPageNumberProperty, value); }
        }

        public static readonly DependencyProperty RecordNumberTitleProperty = DependencyProperty.Register("RecordNumberTitle", typeof(string), typeof(PageNavigator));
        public string RecordNumberTitle {
            get { return (string)this.GetValue(RecordNumberTitleProperty); }
            set { this.SetValue(RecordNumberTitleProperty, value); }
        }

        public static readonly DependencyProperty PageSizeVisibilityProperty = DependencyProperty.Register("PageSizeVisibility", typeof(Visibility), typeof(PageNavigator), new FrameworkPropertyMetadata(Visibility.Collapsed));
        public Visibility PageSizeVisibility {
            get { return (Visibility)this.GetValue(PageSizeVisibilityProperty); }
            set { this.SetValue(PageSizeVisibilityProperty, value); }
        }

        public static readonly DependencyProperty PageSizeTitleProperty = DependencyProperty.Register("PageSizeTitle", typeof(string), typeof(PageNavigator));
        public string PageSizeTitle {
            get { return (string)this.GetValue(PageSizeTitleProperty); }
            set { this.SetValue(PageSizeTitleProperty, value); }
        }

        public static readonly DependencyProperty PageTitleProperty = DependencyProperty.Register("PageTitle", typeof(string), typeof(PageNavigator));
        public string PageTitle {
            get { return (string)this.GetValue(PageTitleProperty); }
            set { this.SetValue(PageTitleProperty, value); }
        }

        public static readonly DependencyProperty PageNavigatorBrushProperty = DependencyProperty.Register("PageNavigatorBrush", typeof(Brush), typeof(PageNavigator));
        public Brush PageNavigatorBrush {
            get { return (Brush)this.GetValue(PageNavigatorBrushProperty); }
            set { this.SetValue(PageNavigatorBrushProperty, value); }
        }

        public static readonly RoutedEvent PageChangedEvent = EventManager.RegisterRoutedEvent("PageChanged", RoutingStrategy.Bubble, typeof(RoutedPropertyChangedEventHandler<PageChangedEventArgs>), typeof(PageNavigator));
        public event RoutedPropertyChangedEventHandler<PageChangedEventArgs> PageChanged {
            add { this.AddHandler(PageChangedEvent, value); }
            remove { this.RemoveHandler(PageChangedEvent, value); }
        }
    }

    public class PageChangedEventArgs : RoutedEventArgs {
        public int OldPage { get; }
        public int NewPage { get; }

        public PageChangedEventArgs(int oldPage, int newPage) {
            this.OldPage = oldPage;
            this.NewPage = newPage;
        }
    }
}
