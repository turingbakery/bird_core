import 'dart:io';

// TODO https://github.com/dart-lang/sdk/issues/52273
Z match_io_entity<Z>({
  required FileSystemEntity entity,
  required Z Function(Directory) directory,
  required Z Function(File) file,
  required Z Function(Link) link,
}) {
  if (entity is Directory) {
    return directory(entity);
  } else if (entity is File) {
    return file(entity);
  } else if (entity is Link) {
    return link(entity);
  } else {
    throw Exception(
      "Invalid state. " + entity.toString() + " was expected to be a directory, file or link.",
    );
  }
}

// TODO move this into watcher, remove once https://github.com/dart-lang/sdk/issues/51912 fixed
// TODO fix watcher to not require implementing FileSystemEvent.
Z match_io_event<Z>({
  required FileSystemEvent event,
  required Z Function(FileSystemCreateEvent) create,
  required Z Function(FileSystemModifyEvent) modify,
  required Z Function(FileSystemDeleteEvent) delete,
  required Z Function(FileSystemMoveEvent) move,
}) {
  if (event is FileSystemCreateEvent) {
    return create(event);
  } else if (event is FileSystemModifyEvent) {
    return modify(event);
  } else if (event is FileSystemDeleteEvent) {
    return delete(event);
  } else if (event is FileSystemMoveEvent) {
    return move(event);
  } else {
    throw Exception(
      "Invalid state. " + event.toString() + " was expected to be a creation, modification, deletion or move event.",
    );
  }
}
