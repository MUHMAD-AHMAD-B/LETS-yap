import 'dart:developer';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yapping/Api/api.dart';
import 'package:yapping/Helpers/dateutil.dart';
import 'package:yapping/Helpers/dialogs.dart';
import 'package:yapping/main.dart';
import 'package:yapping/model/message.dart';

class messagecard extends StatefulWidget {
  const messagecard({super.key, required this.message});
  final Message message;

  @override
  State<messagecard> createState() => _messagecardState();
}

class _messagecardState extends State<messagecard> {
  @override
  Widget build(BuildContext context) {
    bool isme=Apis.user.uid == widget.message.fromId;
    return Padding(
      padding: const EdgeInsets.all(3),
      child: InkWell(
        onLongPress: (){
          _showMessageBottomSheet(isme);
        },
        child: isme
            ?_greenMessage() // Message sent by the current user
            : _blueMessage(), // Message received from another user
      ),
    );

  }

  Widget _blueMessage() {
    // Update read status for received messages
    if (widget.message.read.isEmpty) {
      Apis.updateReadStatus(widget.message).then((_) {
        setState(() {}); // Refresh UI after updating the read status
      }).catchError((e) {
        log("Error updating read status: $e");
      });
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Flexible(
          child: Container(
            padding: EdgeInsets.all(mq.width * .04),
            margin: EdgeInsets.symmetric(horizontal: mq.width * .02),
            decoration: BoxDecoration(
              color: Colors.lightBlue.shade100,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
              border: Border.all(color: Colors.blue, width: 1),
            ),
            child: widget.message.type == Type.text
                ? Text(
              widget.message.message, // Display the text message
              style: const TextStyle(fontSize: 16),
            )
                : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Image", // Display "Image" instead of the raw URL
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                SizedBox(height: mq.height * 0.005),
                CachedNetworkImage(
                  imageUrl: widget.message.message,
                  placeholder: (context, url) =>
                  const CircularProgressIndicator(),
                  errorWidget: (context, url, error) =>
                  const Icon(Icons.broken_image),
                  width: 200,
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(left: mq.width * 0.01),
          child: Text(
            dateUtil.getFormattedTime(context: context, time: widget.message.sent),
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ),
      ],
    );
  }

  Widget _greenMessage() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.end, // Align the message to the right
      children: [
        Padding(
          padding: EdgeInsets.only(right: mq.width * 0.02),
          child: Row(
            children: [
              SizedBox(width: mq.width * 0.01),
              if (widget.message.read.isNotEmpty)
                Icon(
                  Icons.done_all_outlined,
                  color: Colors.blueAccent,
                  size: 16,
                ),
              SizedBox(width: mq.width * 0.01),
              Text(
                dateUtil.getFormattedTime(context: context, time: widget.message.sent),
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ),
        Flexible(
          child: Container(
            padding: EdgeInsets.all(mq.width * .04),
            margin: EdgeInsets.symmetric(horizontal: mq.width * .02),
            decoration: BoxDecoration(
              color: Colors.lightGreen.shade100,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
                bottomLeft: Radius.circular(30),
              ),
              border: Border.all(color: Colors.green, width: 1),
            ),
            child: widget.message.type == Type.text
                ? Text(
              widget.message.message, // Display the text message
              style: const TextStyle(fontSize: 16),
            )
                : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Image", // Display "Image" instead of the raw URL
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                SizedBox(height: mq.height * 0.005),
                CachedNetworkImage(
                  imageUrl: widget.message.message,
                  placeholder: (context, url) =>
                  const CircularProgressIndicator(),
                  errorWidget: (context, url, error) =>
                  const Icon(Icons.broken_image),
                  width: 200,
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // bottom sheet for modifying message details
  void _showMessageBottomSheet(bool isMe) {
    showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20), topRight: Radius.circular(20))),
        builder: (_) {
          return ListView(
            shrinkWrap: true,
            children: [
              //black divider
              Container(
                height: 4,
                margin: EdgeInsets.symmetric(
                    vertical: mq.height * .015, horizontal: mq.width * .4),
                decoration: const BoxDecoration(
                    color: Colors.grey,
                    borderRadius: BorderRadius.all(Radius.circular(8))),
              ),

              widget.message.type == Type.text
                  ?
              //copy option
              _OptionItem(
                  icon: const Icon(Icons.copy_all_rounded,
                      color: Colors.blue, size: 26),
                  name: 'Copy Text',
                  onTap: (ctx) async {
                    await Clipboard.setData(
                        ClipboardData(text: widget.message.message))
                        .then((value) {
                      if (ctx.mounted) {
                        //for hiding bottom sheet
                        Navigator.pop(ctx);

                        Dialogs.showSnackbar(ctx, 'Text Copied!');
                      }
                    });
                  })
                  :
              //save option
              _OptionItem(
                icon: const Icon(Icons.download_rounded, color: Colors.blue, size: 26),
                name: 'Save Image',
                onTap: (ctx) async {
                  try {
                    log('Image Url: ${widget.message.message}');

                    // ✅ Request Storage Permission
                    if (await Apis.requestStoragePermission()) {
                      final success = await Apis.saveNetworkImage(widget.message.message);

                      if (ctx.mounted) {
                        Navigator.pop(ctx); // Hide bottom sheet
                        if (success) {
                          Dialogs.showSnackbar(ctx, 'Image Successfully Saved!');
                        } else {
                          Dialogs.showSnackbar(ctx, 'Failed to save image.');
                        }
                      }
                    } else {
                      log('Storage permission denied');
                      if (ctx.mounted) {
                        Dialogs.showSnackbar(ctx, 'Storage permission denied!');
                      }
                    }
                  } catch (e) {
                    log('Error while saving image: $e');
                  }
                },
              ),

              //separator or divider
              if (isMe)
                Divider(
                  color: Colors.black54,
                  endIndent: mq.width * .04,
                  indent: mq.width * .04,
                ),

              //edit option
              if (widget.message.type == Type.text && isMe)
                _OptionItem(
                    icon: const Icon(Icons.edit, color: Colors.blue, size: 26),
                    name: 'Edit Message',
                    onTap: (ctx) {
                      if (ctx.mounted) {
                        _showMessageUpdateDialog(ctx);

                        //for hiding bottom sheet
                        // Navigator.pop(ctx);
                      }
                    }),

              //delete option
              if (isMe)
                _OptionItem(
                    icon: const Icon(Icons.delete_forever,
                        color: Colors.red, size: 26),
                    name: 'Delete Message',
                    onTap: (ctx) async {
                      await Apis.deleteMessage(widget.message).then((value) {
                        //for hiding bottom sheet
                        if (ctx.mounted) Navigator.pop(ctx);
                      });
                    }),

              //separator or divider
              Divider(
                color: Colors.black54,
                endIndent: mq.width * .04,
                indent: mq.width * .04,
              ),

              //sent time
              _OptionItem(
                  icon: const Icon(Icons.remove_red_eye, color: Colors.blue),
                  name:
                  'Sent At: ${dateUtil.getMessageTime(time: widget.message.sent)}',
                  onTap: (_) {}),

              //read time
              _OptionItem(
                  icon: const Icon(Icons.remove_red_eye, color: Colors.green),
                  name: widget.message.read.isEmpty
                      ? 'Read At: Not seen yet'
                      : 'Read At: ${dateUtil.getMessageTime(time: widget.message.read)}',
                  onTap: (_) {}),
            ],
          );
        });
  }

  //dialog for updating message content
  void _showMessageUpdateDialog(final BuildContext ctx) {
    String updatedMsg = widget.message.message;

    showDialog(
        context: ctx,
        builder: (_) => AlertDialog(
          contentPadding: const EdgeInsets.only(
              left: 24, right: 24, top: 20, bottom: 10),

          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(20))),

          //title
          title: const Row(
            children: [
              Icon(
                Icons.message,
                color: Colors.blue,
                size: 28,
              ),
              Text(' Update Message')
            ],
          ),

          //content
          content: TextFormField(
            initialValue: updatedMsg,
            maxLines: null,
            onChanged: (value) => updatedMsg = value,
            decoration: const InputDecoration(
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(15)))),
          ),

          //actions
          actions: [
            //cancel button
            MaterialButton(
                onPressed: () {
                  //hide alert dialog
                  Navigator.pop(ctx);
                },
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.blue, fontSize: 16),
                )),

            //update button
            MaterialButton(
                onPressed: () {
                  Apis.updateMessage(widget.message, updatedMsg);
                  //hide alert dialog
                  Navigator.pop(ctx);

                  //for hiding bottom sheet
                  Navigator.pop(ctx);
                },
                child: const Text(
                  'Update',
                  style: TextStyle(color: Colors.blue, fontSize: 16),
                ))
          ],
        ));
  }
}

//custom options card (for copy, edit, delete, etc.)
class _OptionItem extends StatelessWidget {
  final Icon icon;
  final String name;
  final Function(BuildContext) onTap;

  const _OptionItem(
      {required this.icon, required this.name, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
        onTap: () => onTap(context),
        child: Padding(
          padding: EdgeInsets.only(
              left: mq.width * .05,
              top: mq.height * .015,
              bottom: mq.height * .015),
          child: Row(children: [
            icon,
            Flexible(
                child: Text('    $name',
                    style: const TextStyle(
                        fontSize: 15,
                        color: Colors.black54,
                        letterSpacing: 0.5)))
          ]),
        ));
  }
}
