export class AgreementItem {
  title: string = '';
  content: string = '';
  expanded: boolean = false;

  constructor(title: string, content: string) {
    this.title = title;
    this.content = content;
  }
}
