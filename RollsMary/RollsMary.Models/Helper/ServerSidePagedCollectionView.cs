using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;

namespace RollsMary.Models {

    public class ServerSidePagedCollectionView<T> : ObservableCollection<T>, IPagedCollectionView {

        #region fields

        private IPagedDataSource<T> _pagedDataSource;

        private int _pageSize;

        private bool _canChangedPage = true;

        private bool _isPageChanging;

        private int _itemCount;

        private int _totalItemCount;

        private int _PageNumber = 1;

        #endregion fields

        #region constructor

        public ServerSidePagedCollectionView(IPagedDataSource<T> pagedDataSource) {
            PageSize = AcsShared.CurrentPageSize;
            _pagedDataSource = pagedDataSource;

            //CmdGoFirst = new RelayCommand(MoveToFirstPage, CanMoveToFirstPage);
            //CmdGoNext = new RelayCommand(MoveToNextPage, CanMoveToNextPage);
            //CmdGoPrev = new RelayCommand(MoveToPreviousPage, CanMoveToPreviousPage);
            //CmdGoLast = new RelayCommand(MoveToLastPage, CanMoveToLastPage);
            //CmdSearch = new RelayCommand<int>(MoveToPage, CanMoveToPage);

            RefreshData(1);
        }

        #endregion constructor

        #region public properties

        public bool CanChangePage {
            private set {
                SetField(ref _canChangedPage, value, "CanChangePage");
            }
            get {
                return _canChangedPage;
            }
        }

        public bool IsPageChanging {
            private set {
                SetField(ref _isPageChanging, value, "IsPageChanging");
            }
            get {
                return _isPageChanging;
            }
        }

        public int ItemCount {
            private set {
                SetField(ref _itemCount, value, "ItemCount");
            }
            get {
                return _itemCount;
            }
        }

        public int TotalPages {
            get {
                return (int)Math.Ceiling((double)TotalItemCount / (double)PageSize);
            }
        }

        public int PageNumber {
            private set {
                SetField(ref _PageNumber, value, "PageNumber");
            }
            get {
                return _PageNumber;
            }
        }

        public int PageSize {
            set {
                SetField(ref _pageSize, value, "PageSize");
                OnPropertyChanged(new PropertyChangedEventArgs("TotalPages"));
            }
            get {
                return _pageSize;
            }
        }

        public int TotalItemCount {
            private set {
                SetField(ref _totalItemCount, value, "TotalItemCount");
                OnPropertyChanged(new PropertyChangedEventArgs("TotalPages"));
            }
            get {
                return _totalItemCount;
            }
        }

        #endregion public properties

        #region public methods

        public bool MoveToFirstPage() {
            RefreshData(1);
            return true;
        }

        public bool MoveToLastPage() {
            RefreshData(TotalPages);
            return true;
        }

        public bool MoveToNextPage() {
            if (PageNumber + 1 > TotalPages) {
                return false;
            }
            else {
                RefreshData(PageNumber + 1);
                return true;
            }
        }

        public bool MoveToPage(int pageIndex) {
            ////if (pageIndex >= TotalPages)
            ////{
            ////    pageIndex = TotalPages;
            ////}
            ////else if (pageIndex < 0)
            ////{
            ////    pageIndex = 0;
            ////}
            RefreshData(pageIndex);
            return true;
        }

        public bool MoveToPreviousPage() {
            if (PageNumber - 1 < 1) {
                return false;
            }
            else {
                RefreshData(PageNumber - 1);
                return true;
            }
        }

        #endregion public methods

        #region events

        public event EventHandler<EventArgs> PageChanged;

        protected void OnPageChanged() {
            if (PageChanged != null) {
                PageChanged(this, EventArgs.Empty);
            }
        }

        #endregion events

        #region private implementation

        /// <summary>
        /// Fetches the data for the given page
        /// </summary>
        private void RefreshData(int newPageIndex) {
            // set the pre-fetch state
            CanChangePage = false;
            IsPageChanging = true;
            //OnPageChanging(newPageIndex);

            _pagedDataSource.FetchData(newPageIndex, response => {
                // process the received data
                DataReceived(response);

                // set the post-fetch state
                PageNumber = newPageIndex;
                OnPageChanged();
                CanChangePage = true;
                IsPageChanging = false;
            });
        }

        /// <summary>
        /// Updates the items exposed by this view with the given data
        /// </summary>
        private void DataReceived(PagedDataResponse<T> response) {
            TotalItemCount = ItemCount = response.TotalItemCount;
            this.ClearItems();

            foreach (var item in response.Items)
                this.Add(item);
        }

        /// <summary>
        /// Sets the given field, raising a PropertyChanged event
        /// </summary>
        private void SetField<T>(ref T field, T value, string propertyName) {
            if (object.Equals(field, value))
                return;

            field = value;
            OnPropertyChanged(new PropertyChangedEventArgs(propertyName));
        }

        #endregion private implementation

        //public RelayCommand CmdGoFirst { get; set; }

        //public RelayCommand CmdGoNext { get; set; }

        //public RelayCommand CmdGoPrev { get; set; }

        //public RelayCommand CmdGoLast { get; set; }

        //public RelayCommand<int> CmdSearch { get; set; }
    }

    /// <summary>
    /// Defines a source of data that can be paged.
    /// </summary>
    public interface IPagedDataSource<TDataType> {

        /// <summary>
        /// Asynchronously returns the data for the given page
        /// </summary>
        void FetchData(int pageNumber, Action<PagedDataResponse<TDataType>> responseCallback);
    }

    /// <summary>
    /// The items returned as a result of a paged data request.
    /// </summary>
    public class PagedDataResponse<TDataType> {

        /// <summary>
        /// The items contained within the requested page
        /// </summary>
        public List<TDataType> Items { get; set; }

        /// <summary>
        /// The total count of all available items
        /// </summary>
        public int TotalItemCount { get; set; }
    }

    // Summary:
    //     Defines methods and properties that a collection view implements to provide
    //     paging capabilities to a collection.
    public interface IPagedCollectionView {

        bool CanChangePage { get; }

        bool IsPageChanging { get; }

        int ItemCount { get; }

        int PageNumber { get; }

        int PageSize { get; set; }

        int TotalItemCount { get; }

        event EventHandler<EventArgs> PageChanged;

        bool MoveToFirstPage();

        bool MoveToLastPage();

        bool MoveToNextPage();

        bool MoveToPage(int pageIndex);

        bool MoveToPreviousPage();
    }
}