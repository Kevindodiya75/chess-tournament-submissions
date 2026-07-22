#!/bin/bash
# Quick Start Script for Chess Tournament Management System

echo "♞ Chess Tournament Management System - Quick Start"
echo "=================================================="
echo ""

# Check if PostgreSQL is running
echo "1. Checking PostgreSQL..."
if command -v psql &> /dev/null; then
    echo "   ✓ PostgreSQL CLI found"
else
    echo "   ⚠ PostgreSQL CLI not found. Make sure PostgreSQL is installed."
fi

echo ""
echo "2. Create database (if not exists):"
echo "   psql -U postgres -c 'CREATE DATABASE chess;'"
echo ""

echo "3. Configure environment:"
echo "   - Copy .env.example to .env.local"
echo "   - Update database credentials"
echo ""

echo "4. Install dependencies:"
echo "   npm install"
echo ""

echo "5. Start development server:"
echo "   npm run dev"
echo ""

echo "6. Open browser:"
echo "   http://localhost:5173"
echo ""

echo "=================================================="
echo "Getting Started in App:"
echo "1. Players → Create your players"
echo "2. Tournaments → Create a tournament"
echo "3. Tournaments → Add players to tournament"
echo "4. Tournaments → Start tournament"
echo "5. Matches → Generate matches"
echo "6. Matches → Record results"
echo "7. Rankings → View final standings"
echo "=================================================="
