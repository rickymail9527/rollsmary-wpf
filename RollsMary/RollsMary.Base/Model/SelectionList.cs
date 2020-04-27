using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Base.Model {

    public class SelectionList<T> :
    ObservableCollection<SelectionItem<T>> {

        #region Properties

        /// <summary>
        /// Returns the selected items in the list
        /// </summary>
        public IEnumerable<T> SelectedItems {
            get { return this.Where(x => x.IsSelected).Select(x => x.Item); }
        }

        /// <summary>
        /// Returns all the items in the SelectionList
        /// </summary>
        public IEnumerable<T> AllItems {
            get { return this.Select(x => x.Item); }
        }

        #endregion Properties

        #region ctor

        public SelectionList(IEnumerable<T> col)
            : base(toSelectionItemEnumerable(col)) {
        }

        #endregion ctor

        #region Public methods

        /// <summary>
        /// Checks if the item exists in the list
        /// </summary>
        /// <param name="item"></param>
        /// <returns></returns>
        public bool Contains(T item) {
            return AllItems.Contains(item);
        }

        /// <summary>
        /// Selects all the items in the list
        /// </summary>
        public void SelectAll() {
            foreach (SelectionItem<T> selectionItem in this) {
                selectionItem.IsSelected = true;
            }
        }

        /// <summary>
        /// Unselects all the items in the list
        /// </summary>
        public void UnselectAll() {
            foreach (SelectionItem<T> selectionItem in this) {
                selectionItem.IsSelected = false;
            }
        }

        #endregion Public methods

        #region Helper methods

        /// <summary>
        /// Creates an SelectionList from any IEnumerable
        /// </summary>
        /// <param name="items"></param>
        /// <returns></returns>
        private static IEnumerable<SelectionItem<T>> toSelectionItemEnumerable(IEnumerable<T> items) {
            List<SelectionItem<T>> list = new List<SelectionItem<T>>();
            foreach (T item in items) {
                SelectionItem<T> selectionItem = new SelectionItem<T>(item);
                list.Add(selectionItem);
            }
            return list;
        }

        #endregion Helper methods
    }
}