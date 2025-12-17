const prisma = require('../config/prisma');

exports.getMessages = async (req, res) => {
  try {
    const userId = req.user.id;
    const messages = await prisma.chatMessage.findMany({
      where: { userId },
      orderBy: { createdAt: "asc" },
    });
    res.json(messages);
  } catch (err) {
    res.status(500).json({ error: "Server error" });
  }
};

exports.sendMessage = async (req, res) => {
  try {
    const userId = req.user.id;
    const { text } = req.body;

    if (!text) return res.status(400).json({ error: "Text is required" });

    const message = await prisma.chatMessage.create({
      data: {
        user: { connect: { id: userId } },
        text,
        sender: "user",
      },
    });

    res.json(message);
  } catch (err) {
    console.error("Chat Send Error:", err);
    res.status(500).json({ error: "Server error" });
  }
};