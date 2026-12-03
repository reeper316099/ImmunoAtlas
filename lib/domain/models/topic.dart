/// Topic pages: an ordered mix of headings, cited facts, diagrams and links, with no prose of their own.
library;

import 'reader.dart';

enum BlockKind { heading, facts, diagram, entries }

/// One piece of a topic page.
class TopicBlock {
  const TopicBlock({required this.kind, this.text = '', this.ids = const []});

  final BlockKind kind;

  /// The heading text; empty for other kinds.
  final String text;

  /// Fact, diagram or entry ids, depending on [kind].
  final List<String> ids;

  /// Parses one block.
  factory TopicBlock.read(Reader r) {
    final kind = r.oneOf('kind', BlockKind.values);
    return kind == BlockKind.heading
        ? TopicBlock(kind: kind, text: r.string('text'))
        : TopicBlock(kind: kind, ids: r.strings('ids'));
  }
}

/// A whole topic page.
class Topic {
  const Topic({required this.id, required this.title, required this.order, required this.blocks});

  final String id, title;
  final int order;
  final List<TopicBlock> blocks;

  /// Parses one topic file.
  factory Topic.read(Reader r) => Topic(
    id: r.string('id'),
    title: r.string('title'),
    order: r.integer('order'),
    blocks: r.objects('blocks', TopicBlock.read),
  );
}
