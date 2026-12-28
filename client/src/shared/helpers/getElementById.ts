export function getElementById<T extends HTMLElement = HTMLElement>(
  id: string,
): T {
  const element = document.querySelector<T>(`#${id}`);

  if (!element) throw new Error(`Can not get element with id ${id}`);

  return element;
}
