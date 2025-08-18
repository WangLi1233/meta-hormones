import { BaseViewModel } from '../viewmodel/BaseViewModel';

export abstract class BaseController<T extends BaseViewModel> {
  viewModel: T

  constructor(viewModel: T) {
    this.viewModel = viewModel
  }

  abstract aboutToAppear()

  abstract onPageShow()

  abstract onPageHide()

  abstract aboutToDisappear()

  abstract onBackPress(): boolean | void
}